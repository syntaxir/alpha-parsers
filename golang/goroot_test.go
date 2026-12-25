package golang_test

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

// gorootSrc returns the source directory of the standard library of the go command of PATH, where go
// test puts the toolchain that runs it. runtime.GOROOT is "" in a test binary built with -trimpath. It
// fails the test when those sources are not there, which would leave it nothing to compare.
func gorootSrc(tb testing.TB) string {
	tb.Helper()
	out, err := exec.Command("go", "env", "GOROOT").Output()
	if err != nil {
		tb.Fatalf("go env GOROOT: %v", err)
	}
	src := filepath.Join(strings.TrimSpace(string(out)), "src")
	if _, err := os.Stat(filepath.Join(src, "go", "parser", "parser.go")); err != nil {
		tb.Fatalf("GOROOT sources are not available: %v", err)
	}
	return src
}
