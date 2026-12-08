package main

/*
#include <stdlib.h>
*/
import "C"

import (
	"encoding/json"
	"fmt"
	"sync"
	"unsafe"
)

type command struct {
	Action string `json:"action"`
	ID     string `json:"id"`
	Source string `json:"source"`
	Limits
}

var sessions sync.Map

//export TvBoxTorrentCommand
func TvBoxTorrentCommand(payload *C.char) *C.char {
	var request command
	err := json.Unmarshal([]byte(C.GoString(payload)), &request)
	var result any = struct{}{}
	if err == nil {
		result, err = runCommand(request)
	}
	if err != nil {
		result = map[string]string{"error": err.Error()}
	}
	data, err := json.Marshal(result)
	if err != nil {
		return C.CString(`{"error":"Could not encode torrent response"}`)
	}
	return C.CString(string(data))
}

func runCommand(request command) (any, error) {
	switch request.Action {
	case "open":
		session, err := openTorrent(request.Source, request.Limits)
		if err != nil {
			return nil, err
		}
		sessions.Store(session.id, session)
		return session.details(), nil
	case "close":
		if value, ok := sessions.LoadAndDelete(request.ID); ok {
			value.(*torrentSession).close()
		}
		return struct{}{}, nil
	case "limits", "stats":
		value, ok := sessions.Load(request.ID)
		if !ok {
			return nil, fmt.Errorf("torrent session has ended")
		}
		session := value.(*torrentSession)
		if request.Action == "stats" {
			return session.stats()
		}
		return struct{}{}, session.updateLimits(request.Limits)
	default:
		return nil, fmt.Errorf("unknown torrent command")
	}
}

//export TvBoxFreeString
func TvBoxFreeString(ptr *C.char) {
	C.free(unsafe.Pointer(ptr))
}

func main() {}
