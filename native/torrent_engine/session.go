package main

import (
	"bytes"
	"context"
	"crypto/rand"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/anacrolix/torrent"
	"github.com/anacrolix/torrent/metainfo"
	sqliteStorage "github.com/anacrolix/torrent/storage/sqlite"
	"golang.org/x/time/rate"
)

const (
	metadataTimeout = 30 * time.Second
	readTimeout     = 45 * time.Second
	maxMetainfoSize = 16 << 20
)

type Limits struct {
	DownloadKiB    int    `json:"downloadKiB"`
	UploadKiB      int    `json:"uploadKiB"`
	MaxConnections int    `json:"maxConnections"`
	CacheBytes     int64  `json:"cacheBytes"`
	CachePath      string `json:"cachePath"`
}

type fileEntry struct {
	Index int    `json:"index"`
	Path  string `json:"path"`
	Size  int64  `json:"size"`
}

type torrentSession struct {
	id         string
	url        string
	files      []*torrent.File
	server     *http.Server
	listener   net.Listener
	torrent    *torrent.Torrent
	client     *torrent.Client
	upload     *rate.Limiter
	download   *rate.Limiter
	readahead  int64
	cachePath  string
	closeCache func() error

	mu     sync.RWMutex
	closed bool
}

func openTorrent(source string, limits Limits) (_ *torrentSession, err error) {
	ctx, cancel := context.WithTimeout(context.Background(), metadataTimeout)
	defer cancel()

	spec, err := torrentSpec(ctx, source)
	if err != nil {
		return nil, err
	}
	if limits.CacheBytes < 1<<20 {
		return nil, errors.New("native torrent cache must be at least 1 MiB")
	}

	cachePath, err := os.MkdirTemp(limits.CachePath, "tvbox-p2p-")
	if err != nil {
		return nil, err
	}
	session := &torrentSession{id: rand.Text(), cachePath: cachePath}
	defer func() {
		if err != nil {
			session.close()
		}
	}()
	var opts sqliteStorage.NewDirectStorageOpts
	opts.Path = filepath.Join(cachePath, "pieces.db")
	opts.Capacity = limits.CacheBytes
	cache, err := sqliteStorage.NewDirectStorage(opts)
	if err != nil {
		return nil, err
	}
	session.closeCache = cache.Close

	session.upload = rate.NewLimiter(transferRate(limits.UploadKiB), 256<<10)
	session.download = rate.NewLimiter(transferRate(limits.DownloadKiB), 256<<10)
	config := torrent.NewDefaultClientConfig()
	config.ListenPort = 0
	config.NoDefaultPortForwarding = true
	config.DefaultStorage = cache
	config.UploadRateLimiter = session.upload
	config.DownloadRateLimiter = session.download
	config.EstablishedConnsPerTorrent = max(1, limits.MaxConnections)
	config.MaxUnverifiedBytes = min(limits.CacheBytes, 32<<20)
	session.client, err = torrent.NewClient(config)
	if err != nil {
		return nil, err
	}
	session.torrent, _, err = session.client.AddTorrentSpec(spec)
	if err != nil {
		return nil, err
	}
	select {
	case <-session.torrent.GotInfo():
	case <-ctx.Done():
		return nil, errors.New("timed out waiting for torrent metadata")
	}
	if session.torrent.Info().PieceLength > limits.CacheBytes {
		return nil, errors.New("torrent piece exceeds configured cache size")
	}
	session.files = session.torrent.Files()
	if len(session.files) == 0 {
		return nil, errors.New("torrent contains no files")
	}
	session.readahead = min(limits.CacheBytes/4, 2<<20)
	session.listener, err = net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		return nil, err
	}
	session.url = "http://" + session.listener.Addr().String() + "/" + session.id + "/"
	session.server = &http.Server{
		Handler:           http.HandlerFunc(session.serveFile),
		ReadHeaderTimeout: 5 * time.Second,
		IdleTimeout:       15 * time.Second,
	}
	go session.server.Serve(session.listener)
	return session, nil
}

func torrentSpec(ctx context.Context, source string) (*torrent.TorrentSpec, error) {
	if strings.HasPrefix(strings.ToLower(source), "magnet:") {
		return torrent.TorrentSpecFromMagnetUri(source)
	}

	var input io.ReadCloser
	if strings.HasPrefix(strings.ToLower(source), "http://") || strings.HasPrefix(strings.ToLower(source), "https://") {
		request, err := http.NewRequestWithContext(ctx, http.MethodGet, source, nil)
		if err != nil {
			return nil, err
		}
		client := &http.Client{CheckRedirect: func(request *http.Request, via []*http.Request) error {
			if request.URL.Scheme == "magnet" {
				return http.ErrUseLastResponse
			}
			if len(via) >= 10 {
				return errors.New("too many torrent metadata redirects")
			}
			return nil
		}}
		response, err := client.Do(request)
		if err != nil {
			return nil, err
		}
		if response.StatusCode != http.StatusOK {
			response.Body.Close()
			location, err := response.Location()
			if err == nil && location.Scheme == "magnet" && response.StatusCode/100 == 3 {
				return torrent.TorrentSpecFromMagnetUri(location.String())
			}
			return nil, fmt.Errorf("torrent metadata HTTP status: %d", response.StatusCode)
		}
		input = response.Body
	} else {
		file, err := os.Open(source)
		if err != nil {
			return nil, err
		}
		input = file
	}
	defer input.Close()
	data, err := io.ReadAll(io.LimitReader(input, maxMetainfoSize+1))
	if err != nil {
		return nil, err
	}
	if len(data) > maxMetainfoSize {
		return nil, errors.New("torrent metadata exceeds 16 MiB")
	}
	info, err := metainfo.Load(bytes.NewReader(data))
	if err != nil {
		return nil, err
	}
	return torrent.TorrentSpecFromMetaInfoErr(info)
}

func (session *torrentSession) details() map[string]any {
	files := make([]fileEntry, len(session.files))
	for index, file := range session.files {
		files[index] = fileEntry{index, file.DisplayPath(), file.Length()}
	}
	return map[string]any{"id": session.id, "url": session.url, "files": files}
}

func (session *torrentSession) serveFile(w http.ResponseWriter, r *http.Request) {
	indexPath, ok := strings.CutPrefix(r.URL.Path, "/"+session.id+"/")
	index, err := strconv.Atoi(indexPath)
	if !ok || err != nil || index < 0 || index >= len(session.files) {
		http.NotFound(w, r)
		return
	}
	if r.Method != http.MethodGet && r.Method != http.MethodHead {
		w.Header().Set("Allow", "GET, HEAD")
		w.WriteHeader(http.StatusMethodNotAllowed)
		return
	}

	session.mu.RLock()
	defer session.mu.RUnlock()
	if session.closed {
		http.NotFound(w, r)
		return
	}
	file := session.files[index]
	reader := file.NewReader()
	defer reader.Close()
	reader.SetReadahead(session.readahead)
	http.ServeContent(w, r, file.DisplayPath(), time.Time{}, &streamReader{
		Reader:  reader,
		context: r.Context(),
	})
}

type streamReader struct {
	torrent.Reader
	context context.Context
}

func (reader *streamReader) Read(data []byte) (int, error) {
	ctx, cancel := context.WithTimeout(reader.context, readTimeout)
	defer cancel()
	return reader.ReadContext(ctx, data)
}

func transferRate(kib int) rate.Limit {
	if kib <= 0 {
		return rate.Inf
	}
	return rate.Limit(float64(kib) * 1024)
}

func (session *torrentSession) updateLimits(limits Limits) error {
	session.mu.RLock()
	defer session.mu.RUnlock()
	if session.closed {
		return errors.New("torrent session has ended")
	}
	session.download.SetLimit(transferRate(limits.DownloadKiB))
	session.upload.SetLimit(transferRate(limits.UploadKiB))
	session.torrent.SetMaxEstablishedConns(max(1, limits.MaxConnections))
	return nil
}

func (session *torrentSession) stats() (map[string]any, error) {
	session.mu.RLock()
	defer session.mu.RUnlock()
	if session.closed {
		return nil, errors.New("torrent session has ended")
	}
	stats := session.torrent.Stats()
	return map[string]any{
		"activePeers":     stats.ActivePeers,
		"totalPeers":      stats.TotalPeers,
		"downloadedBytes": stats.BytesReadUsefulData.Int64(),
	}, nil
}

func (session *torrentSession) close() {
	if session.server != nil {
		session.server.Close()
	}
	if session.listener != nil {
		session.listener.Close()
	}
	session.mu.Lock()
	defer session.mu.Unlock()
	session.closed = true
	if session.client != nil {
		session.client.Close()
	}
	if session.closeCache != nil {
		session.closeCache()
	}
	os.RemoveAll(session.cachePath)
}
