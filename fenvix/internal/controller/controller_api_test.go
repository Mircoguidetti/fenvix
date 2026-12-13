//go:build api

// Prove del controller contro un apiserver 1.35 vero (envtest). Si lanciano con: make prove-api
package controller

import (
	"context"
	"encoding/json"
	"testing"
	"time"

	corev1 "k8s.io/api/core/v1"
	"k8s.io/apimachinery/pkg/api/resource"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/apimachinery/pkg/runtime"
	clientgoscheme "k8s.io/client-go/kubernetes/scheme"
	ctrl "sigs.k8s.io/controller-runtime"
	"sigs.k8s.io/controller-runtime/pkg/client"
	"sigs.k8s.io/controller-runtime/pkg/config"
	metricsserver "sigs.k8s.io/controller-runtime/pkg/metrics/server"

	"github.com/Mircoguidetti/fenvix/fenvix/internal/stato"
	fenvixenv "github.com/Mircoguidetti/fenvix/fenvix/test/envtest"
)

func avvia(t *testing.T) (context.Context, client.Client) {
	cfg := fenvixenv.Avvia(t)
	sch := runtime.NewScheme()
	if err := clientgoscheme.AddToScheme(sch); err != nil {
		t.Fatal(err)
	}
	salta := true // ogni prova ha il suo apiserver e il suo manager nello stesso processo
	mgr, err := ctrl.NewManager(cfg, ctrl.Options{Scheme: sch, Metrics: metricsserver.Options{BindAddress: "0"},
		Controller: config.Controller{SkipNameValidation: &salta}})
	if err != nil {
		t.Fatal(err)
	}
	if err := (&Riconciliatore{Client: mgr.GetClient()}).Registra(mgr); err != nil {
		t.Fatal(err)
	}
	ctx, annulla := context.WithCancel(context.Background())
	fatto := make(chan error, 1)
	go func() { fatto <- mgr.Start(ctx) }()
	t.Cleanup(func() {
		annulla()
		if err := <-fatto; err != nil {
			t.Errorf("manager: %v", err)
		}
	})
	c, err := client.New(cfg, client.Options{Scheme: sch})
	if err != nil {
		t.Fatal(err)
	}
	return ctx, c
}

func nuovoPod(nome string, req, lim string, sandbox bool) *corev1.Pod {
	r := corev1.ResourceRequirements{
		Requests: corev1.ResourceList{corev1.ResourceMemory: resource.MustParse(req), corev1.ResourceCPU: resource.MustParse("100m")},
		Limits:   corev1.ResourceList{corev1.ResourceMemory: resource.MustParse(lim), corev1.ResourceCPU: resource.MustParse("100m")},
	}
	p := &corev1.Pod{
		ObjectMeta: metav1.ObjectMeta{Name: nome, Namespace: "default", Labels: map[string]string{}},
		Spec:       corev1.PodSpec{Containers: []corev1.Container{{Name: "c", Image: "x", Resources: r}}},
	}
	if sandbox {
		p.Labels[stato.EtichettaSandbox] = "true"
	}
	return p
}

// fenvixd simula le scritture di fenvixd: solo le sue chiavi.
func fenvixd(t *testing.T, ctx context.Context, c client.Client, p *corev1.Pod, n stato.Nodo, attiva map[string]int64) {
	t.Helper()
	if err := c.Get(ctx, client.ObjectKeyFromObject(p), p); err != nil {
		t.Fatal(err)
	}
	prima := p.DeepCopy()
	if p.Annotations == nil {
		p.Annotations = map[string]string{}
	}
	p.Annotations[stato.ChiaveNodo] = string(n)
	if attiva != nil {
		b, _ := json.Marshal(attiva)
		p.Annotations[stato.ChiaveMemoriaAttiva] = string(b)
	}
	if err := c.Patch(ctx, p, client.MergeFrom(prima)); err != nil {
		t.Fatal(err)
	}
}

func aspetta(t *testing.T, ctx context.Context, c client.Client, p *corev1.Pod, cosa string, cond func(*corev1.Pod) bool) {
	t.Helper()
	fine := time.Now().Add(20 * time.Second)
	for time.Now().Before(fine) {
		if err := c.Get(ctx, client.ObjectKeyFromObject(p), p); err != nil {
			t.Fatal(err)
		}
		if cond(p) {
			return
		}
		time.Sleep(50 * time.Millisecond)
	}
	t.Fatalf("scaduto aspettando: %s (annotazioni %v, richieste %v)", cosa, p.Annotations, p.Spec.Containers[0].Resources)
}

func memReq(p *corev1.Pod) string {
	q := p.Spec.Containers[0].Resources.Requests[corev1.ResourceMemory]
	return q.String()
}
func memLim(p *corev1.Pod) string {
	q := p.Spec.Containers[0].Resources.Limits[corev1.ResourceMemory]
	return q.String()
}

func TestCicloDormiSveglia(t *testing.T) {
	ctx, c := avvia(t)
	p := nuovoPod("sb", "1Gi", "2Gi", true)
	if err := c.Create(ctx, p); err != nil {
		t.Fatal(err)
	}
	if p.Status.QOSClass != corev1.PodQOSBurstable {
		t.Fatalf("qos = %q", p.Status.QOSClass)
	}
	if err := fenvixenv.Attua(ctx, c, p); err != nil { // il kubelet ha avviato il pod
		t.Fatal(err)
	}

	// fenvixd vede la sandbox ferma e riporta la memoria attiva
	fenvixd(t, ctx, c, p, stato.NodoFermo, map[string]int64{"c": 200 << 20})
	aspetta(t, ctx, c, p, "richiesta abbassata e voluto=dorme", func(p *corev1.Pod) bool {
		return stato.LeggiVoluto(p) == stato.VolutoDorme && memReq(p) == "200Mi"
	})
	if memLim(p) != "2Gi" {
		t.Fatalf("il limite non deve cambiare: %s", memLim(p))
	}
	o, err := stato.LeggiOriginali(p)
	if err != nil || o["c"].Richiesta != "1Gi" || o["c"].Limite != "2Gi" {
		t.Fatalf("originali = %+v, %v", o, err)
	}

	// regola contro la gara con il kubelet: prima dell'attuazione fenvixd non tocca memory.swap.max
	if a := stato.DecidiNodo(stato.LeggiVoluto(p), stato.LeggiNodo(p), stato.Attuato(p)); a != stato.NodoAspettaKubelet {
		t.Fatalf("prima dell'attuazione: %v, atteso aspetta-kubelet", a)
	}
	if err := fenvixenv.Attua(ctx, c, p); err != nil {
		t.Fatal(err)
	}
	if a := stato.DecidiNodo(stato.LeggiVoluto(p), stato.LeggiNodo(p), stato.Attuato(p)); a != stato.NodoLibera {
		t.Fatalf("dopo l'attuazione: %v, atteso libera", a)
	}
	fenvixd(t, ctx, c, p, stato.NodoDorme, nil)

	// mentre dorme fenvixd riporta una memoria attiva più bassa: nessun nuovo ridimensionamento (il kubelet
	// riscriverebbe memory.swap.max = 0)
	fenvixd(t, ctx, c, p, stato.NodoDorme, map[string]int64{"c": 100 << 20})
	time.Sleep(time.Second)
	if err := c.Get(ctx, client.ObjectKeyFromObject(p), p); err != nil {
		t.Fatal(err)
	}
	if memReq(p) != "200Mi" {
		t.Fatalf("ridimensionato mentre dorme: %s", memReq(p))
	}

	// segnale: serve la sveglia
	fenvixd(t, ctx, c, p, stato.NodoServeSveglia, nil)
	aspetta(t, ctx, c, p, "richiesta rialzata e voluto=sveglio", func(p *corev1.Pod) bool {
		return stato.LeggiVoluto(p) == stato.VolutoSveglio && memReq(p) == "1Gi" && memLim(p) == "2Gi"
	})
	if a := stato.DecidiNodo(stato.LeggiVoluto(p), stato.LeggiNodo(p), stato.Attuato(p)); a != stato.NodoRichiama {
		t.Fatalf("dopo la sveglia: %v, atteso richiama", a)
	}
}

func TestMinimoETetto(t *testing.T) {
	ctx, c := avvia(t)
	piccolo := nuovoPod("piccolo", "1Gi", "2Gi", true)
	grande := nuovoPod("grande", "1Gi", "2Gi", true)
	for _, p := range []*corev1.Pod{piccolo, grande} {
		if err := c.Create(ctx, p); err != nil {
			t.Fatal(err)
		}
	}
	fenvixd(t, ctx, c, piccolo, stato.NodoFermo, map[string]int64{"c": 1 << 20})
	fenvixd(t, ctx, c, grande, stato.NodoFermo, map[string]int64{"c": 3 << 30})
	aspetta(t, ctx, c, piccolo, "mai sotto il minimo", func(p *corev1.Pod) bool { return memReq(p) == "64Mi" })
	aspetta(t, ctx, c, grande, "mai sopra l'originale", func(p *corev1.Pod) bool {
		return stato.LeggiVoluto(p) == stato.VolutoDorme && memReq(p) == "1Gi"
	})
}

// Pod che il controller non deve toccare: senza etichetta, Guaranteed, senza memoria attiva.
func TestPodNonToccati(t *testing.T) {
	ctx, c := avvia(t)
	senzaEtichetta := nuovoPod("libero", "1Gi", "2Gi", false)
	garantito := nuovoPod("garantito", "1Gi", "1Gi", true)
	senzaDati := nuovoPod("senzadati", "1Gi", "2Gi", true)
	for _, p := range []*corev1.Pod{senzaEtichetta, garantito, senzaDati} {
		if err := c.Create(ctx, p); err != nil {
			t.Fatal(err)
		}
	}
	if garantito.Status.QOSClass != corev1.PodQOSGuaranteed {
		t.Fatalf("qos = %q", garantito.Status.QOSClass)
	}
	fenvixd(t, ctx, c, senzaEtichetta, stato.NodoFermo, map[string]int64{"c": 200 << 20})
	fenvixd(t, ctx, c, garantito, stato.NodoFermo, map[string]int64{"c": 200 << 20})
	fenvixd(t, ctx, c, senzaDati, stato.NodoFermo, nil)
	// un pod di controllo che invece cambia, per sapere che il controller ha già girato
	controllo := nuovoPod("controllo", "1Gi", "2Gi", true)
	if err := c.Create(ctx, controllo); err != nil {
		t.Fatal(err)
	}
	fenvixd(t, ctx, c, controllo, stato.NodoFermo, map[string]int64{"c": 200 << 20})
	aspetta(t, ctx, c, controllo, "pod di controllo abbassato", func(p *corev1.Pod) bool { return memReq(p) == "200Mi" })
	time.Sleep(500 * time.Millisecond)
	for _, p := range []*corev1.Pod{senzaEtichetta, garantito, senzaDati} {
		if err := c.Get(ctx, client.ObjectKeyFromObject(p), p); err != nil {
			t.Fatal(err)
		}
		if memReq(p) != "1Gi" || stato.LeggiVoluto(p) != "" {
			t.Errorf("%s toccato: richiesta %s, voluto %q", p.Name, memReq(p), stato.LeggiVoluto(p))
		}
	}
}

// Riavvio a metà: voluto=dorme già scritto, ridimensionamento non fatto. Il controller riprende.
func TestRipresaDopoRiavvio(t *testing.T) {
	ctx, c := avvia(t)
	p := nuovoPod("ripresa", "1Gi", "2Gi", true)
	o, _ := stato.ScriviOriginali(stato.OriginaliDa(p))
	p.Annotations = map[string]string{
		stato.ChiaveVoluto: string(stato.VolutoDorme), stato.ChiaveOriginali: o,
		stato.ChiaveNodo: string(stato.NodoFermo), stato.ChiaveMemoriaAttiva: `{"c":314572800}`,
	}
	if err := c.Create(ctx, p); err != nil {
		t.Fatal(err)
	}
	aspetta(t, ctx, c, p, "ridimensionamento ripreso", func(p *corev1.Pod) bool { return memReq(p) == "300Mi" })
}

// Annotazione degli originali rovinata: il controller non tocca il pod.
func TestOriginaliRovinati(t *testing.T) {
	ctx, c := avvia(t)
	p := nuovoPod("rovinato", "1Gi", "2Gi", true)
	p.Annotations = map[string]string{
		stato.ChiaveVoluto: string(stato.VolutoDorme), stato.ChiaveOriginali: "{rotto",
		stato.ChiaveNodo: string(stato.NodoServeSveglia),
	}
	if err := c.Create(ctx, p); err != nil {
		t.Fatal(err)
	}
	time.Sleep(time.Second)
	if err := c.Get(ctx, client.ObjectKeyFromObject(p), p); err != nil {
		t.Fatal(err)
	}
	if memReq(p) != "1Gi" || stato.LeggiVoluto(p) != stato.VolutoDorme {
		t.Fatalf("pod toccato con originali rovinati: %s %q", memReq(p), stato.LeggiVoluto(p))
	}
}
