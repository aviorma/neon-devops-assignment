package main

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestHandleRoot(t *testing.T) {
	req := httptest.NewRequest(http.MethodGet, "/", nil)
	w := httptest.NewRecorder()

	handleRoot(w, req)

	if w.Code != http.StatusOK {
		t.Errorf("Expected status 200, got %d", w.Code)
	}

	body := w.Body.String()
	if body != "Hello, World!\n" {
		t.Errorf("Expected 'Hello, World!\\n', got '%s'", body)
	}
}

func TestHandleLiveness(t *testing.T) {
	req := httptest.NewRequest(http.MethodGet, "/health/liveness", nil)
	w := httptest.NewRecorder()

	handleLiveness(w, req)

	if w.Code != http.StatusOK {
		t.Errorf("Expected status 200, got %d", w.Code)
	}

	body := w.Body.String()
	if body != "alive\n" {
		t.Errorf("Expected 'alive\\n', got '%s'", body)
	}
}

func TestHandleReadiness(t *testing.T) {
	req := httptest.NewRequest(http.MethodGet, "/health/readiness", nil)
	w := httptest.NewRecorder()

	handleReadiness(w, req)

	if w.Code != http.StatusOK {
		t.Errorf("Expected status 200, got %d", w.Code)
	}

	body := w.Body.String()
	if body != "ready\n" {
		t.Errorf("Expected 'ready\\n', got '%s'", body)
	}
}
