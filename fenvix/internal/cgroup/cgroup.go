// Package cgroup nasconde le differenze tra cgroup v1 e v2 e tra i driver cgroupfs e systemd del kubelet.
// Funziona su qualsiasi radice: la radice vera (/sys/fs/cgroup) o un albero finto creato dai test.
//
// Le scritture non creano mai file (niente O_CREAT): nel cgroupfs un file che manca vuol dire un controller
// assente o un cgroup sparito, e deve tornare come errore (ENOENT), non sparire in silenzio.
package cgroup

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"syscall"
)

// Versione della gerarchia dei cgroup.
type Versione int

const (
	V1 Versione = 1
	V2 Versione = 2
)

// Driver del kubelet: decide i nomi delle cartelle.
type Driver int

const (
	Cgroupfs Driver = iota
	Systemd
)

// Classe QoS del pod, che decide la cartella intermedia.
type Classe string

const (
	Guaranteed Classe = "Guaranteed"
	Burstable  Classe = "Burstable"
	BestEffort Classe = "BestEffort"
)

// ErrNonSupportato: l'operazione non esiste in questa versione dei cgroup.
var ErrNonSupportato = errors.New("operazione non supportata da questa versione dei cgroup")

// ErrNonTrovato: il cgroup del container non c'è (container non ancora partito, o già finito).
var ErrNonTrovato = errors.New("cgroup del container non trovato")

// FS è una gerarchia di cgroup con la sua radice.
type FS struct {
	Radice   string // per v1 la cartella che contiene i controller (memory, freezer...); per v2 la radice unificata
	Versione Versione
	Driver   Driver
	// scrivi si può sostituire nei test per simulare gli errori del kernel (EAGAIN, EBUSY).
	scrivi func(percorso, valore string) error
}

// Nuovo crea un FS con la scrittura vera.
func Nuovo(radice string, v Versione, d Driver) *FS {
	return &FS{Radice: radice, Versione: v, Driver: d, scrivi: scriviFile}
}

// Rileva la versione guardando la radice: cgroup.controllers esiste solo in v2; in v1 c'è la cartella memory.
func Rileva(radice string) (Versione, error) {
	if _, err := os.Stat(filepath.Join(radice, "cgroup.controllers")); err == nil {
		return V2, nil
	}
	if fi, err := os.Stat(filepath.Join(radice, "memory")); err == nil && fi.IsDir() {
		return V1, nil
	}
	return 0, fmt.Errorf("radice %s: né cgroup v2 (cgroup.controllers) né v1 (memory/)", radice)
}

func scriviFile(percorso, valore string) error {
	f, err := os.OpenFile(percorso, os.O_WRONLY|os.O_TRUNC, 0)
	if err != nil {
		return err
	}
	_, err = f.WriteString(valore)
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	return err
}

func (fs *FS) scriviIn(dir, file, valore string) error {
	if err := fs.scrivi(filepath.Join(dir, file), valore); err != nil {
		return fmt.Errorf("scrittura di %q in %s: %w", valore, filepath.Join(dir, file), err)
	}
	return nil
}

func leggi(dir, file string) (string, error) {
	b, err := os.ReadFile(filepath.Join(dir, file))
	if err != nil {
		return "", fmt.Errorf("lettura di %s: %w", filepath.Join(dir, file), err)
	}
	return strings.TrimSpace(string(b)), nil
}

// base è la cartella da cui partono le cartelle del kubelet: in v1 dipende dal controller.
func (fs *FS) base(controller string) string {
	if fs.Versione == V1 {
		return filepath.Join(fs.Radice, controller)
	}
	return fs.Radice
}

// CartellaPod restituisce la cartella del pod per un controller ("memory" o "freezer"; ignorato in v2).
// Forme del kubelet (pkg/kubelet/cm, nomi dei cgroup dei pod):
//
//	cgroupfs: kubepods[/burstable|/besteffort]/pod<uid>
//	systemd:  kubepods.slice[/kubepods-burstable.slice]/kubepods[-burstable]-pod<uid con _ al posto di ->.slice
func (fs *FS) CartellaPod(controller string, classe Classe, uid string) (string, error) {
	if uid == "" || strings.ContainsAny(uid, "/.") {
		return "", fmt.Errorf("uid del pod non valido: %q", uid)
	}
	b := fs.base(controller)
	var sotto string
	switch classe {
	case Guaranteed:
	case Burstable:
		sotto = "burstable"
	case BestEffort:
		sotto = "besteffort"
	default:
		return "", fmt.Errorf("classe QoS sconosciuta: %q", classe)
	}
	if fs.Driver == Cgroupfs {
		return filepath.Join(b, "kubepods", sotto, "pod"+uid), nil
	}
	u := strings.ReplaceAll(uid, "-", "_")
	if sotto == "" {
		return filepath.Join(b, "kubepods.slice", "kubepods-pod"+u+".slice"), nil
	}
	return filepath.Join(b, "kubepods.slice", "kubepods-"+sotto+".slice", "kubepods-"+sotto+"-pod"+u+".slice"), nil
}

// CartellaContainer trova la cartella del container dentro quella del pod. Il nome cambia con il runtime
// (cgroupfs: l'id nudo; systemd: cri-containerd-<id>.scope, crio-<id>.scope, docker-<id>.scope), quindi si
// cerca la sottocartella che contiene l'id. L'id arriva da status.containerStatuses[].containerID, con o
// senza il prefisso "containerd://".
func (fs *FS) CartellaContainer(controller string, classe Classe, uid, containerID string) (string, error) {
	if i := strings.Index(containerID, "://"); i >= 0 {
		containerID = containerID[i+3:]
	}
	if containerID == "" || strings.ContainsAny(containerID, "/.") {
		return "", fmt.Errorf("id del container non valido: %q", containerID)
	}
	pod, err := fs.CartellaPod(controller, classe, uid)
	if err != nil {
		return "", err
	}
	voci, err := os.ReadDir(pod)
	if errors.Is(err, os.ErrNotExist) {
		return "", fmt.Errorf("%w: pod %s (%s)", ErrNonTrovato, uid, pod)
	}
	if err != nil {
		return "", err
	}
	var trovate []string
	for _, v := range voci {
		if !v.IsDir() {
			continue
		}
		n := v.Name()
		if n == containerID || strings.HasSuffix(n, "-"+containerID+".scope") {
			trovate = append(trovate, filepath.Join(pod, n))
		}
	}
	switch len(trovate) {
	case 0:
		return "", fmt.Errorf("%w: container %s nel pod %s", ErrNonTrovato, containerID, uid)
	case 1:
		return trovate[0], nil
	}
	return "", fmt.Errorf("più cartelle per il container %s: %v", containerID, trovate)
}

// MemoriaUsata in byte (v2 memory.current, v1 memory.usage_in_bytes).
func (fs *FS) MemoriaUsata(dir string) (int64, error) {
	file := "memory.current"
	if fs.Versione == V1 {
		file = "memory.usage_in_bytes"
	}
	s, err := leggi(dir, file)
	if err != nil {
		return 0, err
	}
	return strconv.ParseInt(s, 10, 64)
}

// ScriviSwapMax scrive il tetto dello swap del cgroup (v2, memory.swap.max). byte < 0 vuol dire "max".
// In v1 non esiste un tetto dello swap separato dalla memoria: v1 si usa solo fuori da Kubernetes.
func (fs *FS) ScriviSwapMax(dir string, byte int64) error {
	if fs.Versione == V1 {
		return ErrNonSupportato
	}
	v := "max"
	if byte >= 0 {
		v = strconv.FormatInt(byte, 10)
	}
	return fs.scriviIn(dir, "memory.swap.max", v)
}

// LeggiSwapMax legge memory.swap.max (v2); -1 vuol dire "max".
func (fs *FS) LeggiSwapMax(dir string) (int64, error) {
	if fs.Versione == V1 {
		return 0, ErrNonSupportato
	}
	s, err := leggi(dir, "memory.swap.max")
	if err != nil {
		return 0, err
	}
	if s == "max" {
		return -1, nil
	}
	return strconv.ParseInt(s, 10, 64)
}

// Libera chiede al kernel di liberare fino a totale byte, a pezzi di pezzo byte, controllando il contesto tra un
// pezzo e l'altro (una sola scrittura grande in memory.reclaim blocca finché non ha finito). Si ferma quando il
// kernel risponde EAGAIN (non riesce a liberare il pezzo intero: non c'è altro da prendere). Restituisce i byte
// chiesti con successo. In v1 non c'è memory.reclaim: si usa memory.force_empty, una sola scrittura che svuota
// tutto quello che può.
func (fs *FS) Libera(ctx context.Context, dir string, totale, pezzo int64) (int64, error) {
	if totale <= 0 {
		return 0, nil
	}
	if fs.Versione == V1 {
		if err := ctx.Err(); err != nil {
			return 0, err
		}
		if err := fs.scriviIn(dir, "memory.force_empty", "0"); err != nil {
			return 0, err
		}
		return totale, nil
	}
	if pezzo <= 0 {
		return 0, fmt.Errorf("pezzo non valido: %d", pezzo)
	}
	var fatti int64
	for fatti < totale {
		if err := ctx.Err(); err != nil {
			return fatti, err
		}
		n := min(pezzo, totale-fatti)
		err := fs.scriviIn(dir, "memory.reclaim", strconv.FormatInt(n, 10))
		if errors.Is(err, syscall.EAGAIN) {
			return fatti, nil
		}
		if err != nil {
			return fatti, err
		}
		fatti += n
	}
	return fatti, nil
}

// Congela, Scongela e Congelato: v2 cgroup.freeze / cgroup.events; v1 freezer.state.
// dir è la cartella del cgroup nella gerarchia giusta (in v1 quella del controller freezer).
func (fs *FS) Congela(dir string) error {
	if fs.Versione == V1 {
		return fs.scriviIn(dir, "freezer.state", "FROZEN")
	}
	return fs.scriviIn(dir, "cgroup.freeze", "1")
}

func (fs *FS) Scongela(dir string) error {
	if fs.Versione == V1 {
		return fs.scriviIn(dir, "freezer.state", "THAWED")
	}
	return fs.scriviIn(dir, "cgroup.freeze", "0")
}

// Congelato dice se il congelamento è completo (in v1 FREEZING non è ancora congelato).
func (fs *FS) Congelato(dir string) (bool, error) {
	if fs.Versione == V1 {
		s, err := leggi(dir, "freezer.state")
		return s == "FROZEN", err
	}
	s, err := leggi(dir, "cgroup.events")
	if err != nil {
		return false, err
	}
	for _, riga := range strings.Split(s, "\n") {
		if campi := strings.Fields(riga); len(campi) == 2 && campi[0] == "frozen" {
			return campi[1] == "1", nil
		}
	}
	return false, fmt.Errorf("cgroup.events in %s senza la riga frozen", dir)
}
