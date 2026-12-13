package cgroup

import (
	"context"
	"errors"
	"os"
	"path/filepath"
	"syscall"
	"testing"
)

// albero crea un albero finto con la forma vera del kubelet e restituisce la cartella del container.
func albero(t *testing.T, v Versione, d Driver, classe Classe, uid, nomeContainer string) (*FS, string) {
	t.Helper()
	radice := t.TempDir()
	fs := Nuovo(radice, v, d)
	if v == V2 {
		scrivi(t, filepath.Join(radice, "cgroup.controllers"), "cpu memory\n")
	} else {
		must(t, os.MkdirAll(filepath.Join(radice, "memory"), 0o755))
		must(t, os.MkdirAll(filepath.Join(radice, "freezer"), 0o755))
	}
	pod, err := fs.CartellaPod("memory", classe, uid)
	must(t, err)
	dir := filepath.Join(pod, nomeContainer)
	must(t, os.MkdirAll(dir, 0o755))
	for _, f := range []string{"memory.current", "memory.usage_in_bytes", "memory.swap.max", "memory.reclaim",
		"memory.force_empty", "cgroup.freeze", "cgroup.events", "freezer.state"} {
		scrivi(t, filepath.Join(dir, f), "")
	}
	return fs, dir
}

func scrivi(t *testing.T, p, s string) {
	t.Helper()
	must(t, os.WriteFile(p, []byte(s), 0o644))
}

func must(t *testing.T, err error) {
	t.Helper()
	if err != nil {
		t.Fatal(err)
	}
}

func TestRileva(t *testing.T) {
	for _, v := range []Versione{V1, V2} {
		fs, _ := albero(t, v, Cgroupfs, Burstable, "u1", "c1")
		got, err := Rileva(fs.Radice)
		if err != nil || got != v {
			t.Fatalf("Rileva = %v, %v; atteso %v", got, err, v)
		}
	}
	if _, err := Rileva(t.TempDir()); err == nil {
		t.Fatal("una radice vuota deve dare errore")
	}
}

func TestCartellePerLayout(t *testing.T) {
	uid := "1234-abcd"
	casi := []struct {
		v      Versione
		d      Driver
		classe Classe
		nome   string // nome della cartella del container creata dal runtime
		atteso string // percorso relativo alla radice
	}{
		{V2, Cgroupfs, Burstable, "cid9", "kubepods/burstable/pod1234-abcd/cid9"},
		{V2, Cgroupfs, Guaranteed, "cid9", "kubepods/pod1234-abcd/cid9"},
		{V2, Systemd, Burstable, "cri-containerd-cid9.scope", "kubepods.slice/kubepods-burstable.slice/kubepods-burstable-pod1234_abcd.slice/cri-containerd-cid9.scope"},
		{V2, Systemd, Guaranteed, "crio-cid9.scope", "kubepods.slice/kubepods-pod1234_abcd.slice/crio-cid9.scope"},
		{V2, Systemd, BestEffort, "cri-containerd-cid9.scope", "kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod1234_abcd.slice/cri-containerd-cid9.scope"},
		{V1, Cgroupfs, BestEffort, "cid9", "memory/kubepods/besteffort/pod1234-abcd/cid9"},
		{V1, Systemd, Burstable, "docker-cid9.scope", "memory/kubepods.slice/kubepods-burstable.slice/kubepods-burstable-pod1234_abcd.slice/docker-cid9.scope"},
	}
	for _, c := range casi {
		fs, _ := albero(t, c.v, c.d, c.classe, uid, c.nome)
		got, err := fs.CartellaContainer("memory", c.classe, uid, "containerd://cid9")
		if err != nil {
			t.Errorf("%v: %v", c, err)
			continue
		}
		if rel, _ := filepath.Rel(fs.Radice, got); rel != c.atteso {
			t.Errorf("v%d driver %d %s: %s, atteso %s", c.v, c.d, c.classe, rel, c.atteso)
		}
	}
}

func TestCartellaContainerErrori(t *testing.T) {
	fs, dir := albero(t, V2, Systemd, Burstable, "u1", "cri-containerd-abc.scope")
	if _, err := fs.CartellaContainer("memory", Burstable, "u1", "zzz"); !errors.Is(err, ErrNonTrovato) {
		t.Errorf("container assente: %v, atteso ErrNonTrovato", err)
	}
	if _, err := fs.CartellaContainer("memory", Burstable, "altro", "abc"); !errors.Is(err, ErrNonTrovato) {
		t.Errorf("pod assente: %v, atteso ErrNonTrovato", err)
	}
	// un id che è solo il pezzo finale di un altro id non deve combaciare
	if _, err := fs.CartellaContainer("memory", Burstable, "u1", "bc"); !errors.Is(err, ErrNonTrovato) {
		t.Errorf("id parziale: %v, atteso ErrNonTrovato", err)
	}
	for _, cattivo := range []string{"../x", "", "a/b"} {
		if _, err := fs.CartellaContainer("memory", Burstable, "u1", cattivo); err == nil {
			t.Errorf("id %q deve dare errore", cattivo)
		}
		if _, err := fs.CartellaPod("memory", Burstable, cattivo); err == nil {
			t.Errorf("uid %q deve dare errore", cattivo)
		}
	}
	if _, err := fs.CartellaPod("memory", "Strana", "u1"); err == nil {
		t.Error("classe sconosciuta deve dare errore")
	}
	_ = dir
}

func TestSwapMax(t *testing.T) {
	fs, dir := albero(t, V2, Cgroupfs, Burstable, "u1", "c1")
	must(t, fs.ScriviSwapMax(dir, 512<<20))
	if n, err := fs.LeggiSwapMax(dir); err != nil || n != 512<<20 {
		t.Fatalf("LeggiSwapMax = %d, %v", n, err)
	}
	must(t, fs.ScriviSwapMax(dir, -1))
	if n, _ := fs.LeggiSwapMax(dir); n != -1 {
		t.Fatalf("max letto come %d", n)
	}
	fs1, dir1 := albero(t, V1, Cgroupfs, Burstable, "u1", "c1")
	if err := fs1.ScriviSwapMax(dir1, 1); !errors.Is(err, ErrNonSupportato) {
		t.Fatalf("v1: %v, atteso ErrNonSupportato", err)
	}
	// file assente (controller memoria spento): errore, mai un file creato
	must(t, os.Remove(filepath.Join(dir, "memory.swap.max")))
	if err := fs.ScriviSwapMax(dir, 1); !errors.Is(err, os.ErrNotExist) {
		t.Fatalf("file assente: %v", err)
	}
	if _, err := os.Stat(filepath.Join(dir, "memory.swap.max")); err == nil {
		t.Fatal("la scrittura ha creato un file: non deve")
	}
}

func TestLiberaAPezzi(t *testing.T) {
	fs, dir := albero(t, V2, Cgroupfs, Burstable, "u1", "c1")
	var scritte []string
	fs.scrivi = func(p, v string) error { scritte = append(scritte, v); return nil }
	n, err := fs.Libera(context.Background(), dir, 150<<20, 64<<20)
	if err != nil || n != 150<<20 || len(scritte) != 3 || scritte[2] != "23068672" {
		t.Fatalf("Libera = %d, %v, scritte %v", n, err, scritte)
	}

	// EAGAIN: il kernel non trova altro da liberare; ci si ferma senza errore
	chiamate := 0
	fs.scrivi = func(p, v string) error {
		chiamate++
		if chiamate == 2 {
			return syscall.EAGAIN
		}
		return nil
	}
	n, err = fs.Libera(context.Background(), dir, 1<<30, 64<<20)
	if err != nil || n != 64<<20 {
		t.Fatalf("EAGAIN: %d, %v", n, err)
	}

	// sveglia durante il reclaim: il contesto annullato ferma tra un pezzo e l'altro
	ctx, annulla := context.WithCancel(context.Background())
	chiamate = 0
	fs.scrivi = func(p, v string) error {
		chiamate++
		if chiamate == 2 {
			annulla()
		}
		return nil
	}
	n, err = fs.Libera(ctx, dir, 1<<30, 64<<20)
	if !errors.Is(err, context.Canceled) || n != 128<<20 || chiamate != 2 {
		t.Fatalf("annullato: %d, %v, chiamate %d", n, err, chiamate)
	}

	// errore vero (EBUSY): torna con il percorso
	fs.scrivi = func(p, v string) error { return syscall.EBUSY }
	if _, err := fs.Libera(context.Background(), dir, 1, 1); !errors.Is(err, syscall.EBUSY) {
		t.Fatalf("EBUSY: %v", err)
	}
	if _, err := fs.Libera(context.Background(), dir, 1, 0); err == nil {
		t.Fatal("pezzo 0 deve dare errore")
	}
}

func TestLiberaV1(t *testing.T) {
	fs, dir := albero(t, V1, Cgroupfs, Burstable, "u1", "c1")
	var file string
	fs.scrivi = func(p, v string) error { file = filepath.Base(p); return nil }
	if _, err := fs.Libera(context.Background(), dir, 1<<20, 64<<20); err != nil || file != "memory.force_empty" {
		t.Fatalf("v1: %v, file %s", err, file)
	}
}

func TestCongelaFinto(t *testing.T) {
	fs, dir := albero(t, V2, Cgroupfs, Burstable, "u1", "c1")
	must(t, fs.Congela(dir))
	if b, _ := os.ReadFile(filepath.Join(dir, "cgroup.freeze")); string(b) != "1" {
		t.Fatalf("cgroup.freeze = %q", b)
	}
	scrivi(t, filepath.Join(dir, "cgroup.events"), "populated 1\nfrozen 1\n")
	if c, err := fs.Congelato(dir); err != nil || !c {
		t.Fatalf("Congelato = %v, %v", c, err)
	}
	scrivi(t, filepath.Join(dir, "cgroup.events"), "populated 1\n")
	if _, err := fs.Congelato(dir); err == nil {
		t.Fatal("cgroup.events senza frozen deve dare errore")
	}
	fs1, dir1 := albero(t, V1, Cgroupfs, Burstable, "u1", "c1")
	must(t, fs1.Congela(dir1))
	scrivi(t, filepath.Join(dir1, "freezer.state"), "FREEZING\n")
	if c, _ := fs1.Congelato(dir1); c {
		t.Fatal("FREEZING non è ancora congelato")
	}
	must(t, fs1.Scongela(dir1))
	if b, _ := os.ReadFile(filepath.Join(dir1, "freezer.state")); string(b) != "THAWED" {
		t.Fatalf("freezer.state = %q", b)
	}
}

func TestMemoriaUsata(t *testing.T) {
	fs, dir := albero(t, V1, Cgroupfs, Burstable, "u1", "c1")
	scrivi(t, filepath.Join(dir, "memory.usage_in_bytes"), "4096\n")
	if n, err := fs.MemoriaUsata(dir); err != nil || n != 4096 {
		t.Fatalf("v1 = %d, %v", n, err)
	}
	fs2, dir2 := albero(t, V2, Cgroupfs, Burstable, "u1", "c1")
	scrivi(t, filepath.Join(dir2, "memory.current"), "8192\n")
	if n, err := fs2.MemoriaUsata(dir2); err != nil || n != 8192 {
		t.Fatalf("v2 = %d, %v", n, err)
	}
}
