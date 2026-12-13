//go:build kernel

// Prove sul kernel vero (root). Regole di CLAUDE.md: solo cgroup nuovi creati dalla prova, nella radice di freezer
// (v1) o in /sys/fs/cgroup/unified (v2), che contengono solo un processo creato dalla prova, con uno scongelamento
// automatico a tempo. Si lanciano con: go test -tags kernel ./internal/cgroup/
package cgroup

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"testing"
	"time"
)

func cgroupDiProva(t *testing.T, base string) (string, *exec.Cmd) {
	t.Helper()
	if os.Geteuid() != 0 {
		t.Fatal("serve root (le prove kernel non si saltano: un salto è un fallimento)")
	}
	dir := filepath.Join(base, fmt.Sprintf("fenvix-prova-%d-%d", os.Getpid(), time.Now().UnixNano()))
	must(t, os.Mkdir(dir, 0o755))
	figlio := exec.Command("sleep", "60")
	// pulizia registrata subito: se un passo dopo fallisce, cgroup e processo non restano
	t.Cleanup(func() {
		if figlio.Process != nil {
			_ = figlio.Process.Kill()
			_, _ = figlio.Process.Wait()
		}
		for i := 0; i < 50; i++ {
			if os.Remove(dir) == nil {
				return
			}
			time.Sleep(20 * time.Millisecond)
		}
		t.Errorf("cgroup di prova non tolto: %s", dir)
	})
	must(t, figlio.Start())
	must(t, scriviFile(filepath.Join(dir, "cgroup.procs"), strconv.Itoa(figlio.Process.Pid)))
	return dir, figlio
}

func provaCongela(t *testing.T, fs *FS, dir string) {
	// scongelamento automatico a tempo, anche se la prova si blocca
	sicura := time.AfterFunc(10*time.Second, func() { _ = fs.Scongela(dir) })
	defer sicura.Stop()
	t.Cleanup(func() { _ = fs.Scongela(dir) })

	must(t, fs.Congela(dir))
	ok := false
	for i := 0; i < 100 && !ok; i++ {
		c, err := fs.Congelato(dir)
		must(t, err)
		ok = c
		time.Sleep(10 * time.Millisecond)
	}
	if !ok {
		t.Fatal("il cgroup non risulta congelato entro 1 s")
	}
	must(t, fs.Scongela(dir))
	c, err := fs.Congelato(dir)
	must(t, err)
	if c {
		t.Fatal("il cgroup risulta ancora congelato dopo lo scongelamento")
	}
}

func TestKernelCongelaV1(t *testing.T) {
	fs := Nuovo("/sys/fs/cgroup", V1, Cgroupfs)
	dir, _ := cgroupDiProva(t, "/sys/fs/cgroup/freezer")
	provaCongela(t, fs, dir)
}

func TestKernelCongelaV2(t *testing.T) {
	fs := Nuovo("/sys/fs/cgroup/unified", V2, Cgroupfs)
	dir, _ := cgroupDiProva(t, "/sys/fs/cgroup/unified")
	provaCongela(t, fs, dir)
}

func TestKernelScritturaSenzaCreare(t *testing.T) {
	// nel cgroupfs vero un file di controller assente dà errore e non viene creato
	fs := Nuovo("/sys/fs/cgroup/unified", V2, Cgroupfs)
	dir, _ := cgroupDiProva(t, "/sys/fs/cgroup/unified")
	if err := fs.ScriviSwapMax(dir, 1); err == nil {
		t.Fatal("memory.swap.max non c'è (memoria non su v2 qui): deve dare errore")
	}
}
