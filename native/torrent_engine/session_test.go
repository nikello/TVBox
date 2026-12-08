package main

import (
	"bytes"
	"io"
	"net/http"
	"net/http/httptest"
	"net/url"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/anacrolix/torrent"
	"github.com/anacrolix/torrent/bencode"
	"github.com/anacrolix/torrent/metainfo"
)

func TestMagnetStreamsSelectedFileRanges(t *testing.T) {
	root := t.TempDir()
	bundle := filepath.Join(root, "fixture")
	if err := os.Mkdir(bundle, 0700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(bundle, "notes.txt"), []byte("fixture"), 0600); err != nil {
		t.Fatal(err)
	}
	video := make([]byte, 2<<20)
	for i := range video {
		video[i] = byte(i*13 + i/251)
	}
	if err := os.WriteFile(filepath.Join(bundle, "video.mp4"), video, 0600); err != nil {
		t.Fatal(err)
	}
	info := metainfo.Info{PieceLength: 32 << 10}
	if err := info.BuildFromFilePath(bundle); err != nil {
		t.Fatal(err)
	}
	infoBytes, err := bencode.Marshal(info)
	if err != nil {
		t.Fatal(err)
	}
	metadata := metainfo.MetaInfo{InfoBytes: infoBytes}

	config := torrent.NewDefaultClientConfig()
	config.DataDir = root
	config.ListenHost = func(string) string { return "127.0.0.1" }
	config.ListenPort = 0
	config.DisableIPv6 = true
	config.NoDHT = true
	config.NoDefaultPortForwarding = true
	config.Seed = true
	seeder, err := torrent.NewClient(config)
	if err != nil {
		t.Fatal(err)
	}
	defer seeder.Close()
	if _, err := seeder.AddTorrent(&metadata); err != nil {
		t.Fatal(err)
	}

	cache := t.TempDir()
	magnet := metadata.Magnet(nil, &info).String()
	magnet += "&x.pe=" + url.QueryEscape(seeder.ListenAddrs()[0].String())
	session, err := openTorrent(magnet, Limits{
		CachePath: cache, CacheBytes: 1 << 20, MaxConnections: 5,
	})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() {
		if !session.closed {
			session.close()
		}
	})
	if len(session.files) != 2 || session.files[1].DisplayPath() != "video.mp4" {
		t.Fatalf("unexpected files: %+v", session.details())
	}

	client := &http.Client{Timeout: 10 * time.Second}
	streamURL := session.url + "1"
	for _, sample := range []struct {
		header    string
		length    int
		firstByte int
	}{
		{"bytes=64-255", 192, 64},
		{"bytes=-1024", 1024, len(video) - 1024},
		{"bytes=0-63", 64, 0},
	} {
		request, err := http.NewRequest(http.MethodGet, streamURL, nil)
		if err != nil {
			t.Fatal(err)
		}
		request.Header.Set("Range", sample.header)
		response, err := client.Do(request)
		if err != nil {
			t.Fatal(err)
		}
		actual, err := io.ReadAll(response.Body)
		response.Body.Close()
		if err != nil {
			t.Fatal(err)
		}
		expected := video[sample.firstByte : sample.firstByte+sample.length]
		if response.StatusCode != http.StatusPartialContent || !bytes.Equal(actual, expected) {
			t.Fatalf("range %s returned status %d and %d bytes", sample.header, response.StatusCode, len(actual))
		}
	}
	stats, err := session.stats()
	if err != nil || stats["downloadedBytes"].(int64) == 0 {
		t.Fatalf("expected data downloaded from the seeder: %v, %v", stats, err)
	}

	if err := session.updateLimits(Limits{DownloadKiB: 4096, UploadKiB: 256, MaxConnections: 2}); err != nil {
		t.Fatal(err)
	}
	if session.download.Limit() != 4096*1024 || session.upload.Limit() != 256*1024 {
		t.Fatal("transfer limits were not applied to the active session")
	}
	if previous := session.torrent.SetMaxEstablishedConns(2); previous != 2 {
		t.Fatalf("expected 2 established connections after updating limits, got %d", previous)
	}

	session.close()
	response, err := client.Get(streamURL)
	if err == nil {
		response.Body.Close()
		t.Fatal("stream still accepts connections")
	}
	if entries, err := os.ReadDir(cache); err != nil || len(entries) != 0 {
		t.Fatalf("session cache was not removed: %v, %v", entries, err)
	}
}

func TestTorrentFileMetadata(t *testing.T) {
	meta := metainfo.MetaInfo{InfoBytes: bencode.MustMarshal(metainfo.Info{
		Name: "video.mp4", Length: 1, PieceLength: 1, Pieces: make([]byte, 20),
	})}
	path := filepath.Join(t.TempDir(), "sample.torrent")
	file, err := os.Create(path)
	if err != nil {
		t.Fatal(err)
	}
	err = meta.Write(file)
	file.Close()
	if err != nil {
		t.Fatal(err)
	}

	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path == "/redirect" {
			http.Redirect(w, r, meta.Magnet(nil, nil).String(), http.StatusFound)
			return
		}
		http.ServeFile(w, r, path)
	}))
	defer server.Close()

	for _, source := range []string{path, server.URL + "/download?id=1"} {
		session, err := openTorrent(source, Limits{CachePath: t.TempDir(), CacheBytes: 1 << 20, MaxConnections: 5})
		if err != nil {
			t.Fatal(err)
		}
		defer session.close()
		if len(session.files) != 1 || session.files[0].Length() != 1 {
			t.Fatalf("unexpected files: %+v", session.details())
		}
	}
	spec, err := torrentSpec(t.Context(), server.URL+"/redirect")
	if err != nil {
		t.Fatal(err)
	}
	if spec.InfoHash != meta.HashInfoBytes() {
		t.Fatalf("got infohash %s through redirect", spec.InfoHash)
	}
}
