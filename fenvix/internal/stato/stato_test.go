package stato

import (
	"testing"

	corev1 "k8s.io/api/core/v1"
	"k8s.io/apimachinery/pkg/api/resource"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
)

func TestDecidiController(t *testing.T) {
	casi := []struct {
		voluto  Voluto
		nodo    Nodo
		giu, su bool
		atteso  AzioneController
	}{
		{"", NodoAttivo, false, true, ControllerNiente},
		{"", NodoFermo, false, true, ControllerAbbassa},
		{VolutoSveglio, NodoFermo, false, true, ControllerAbbassa},
		{VolutoDorme, NodoFermo, false, false, ControllerAbbassa}, // voluto scritto, resize non fatto: riprova
		{VolutoDorme, NodoFermo, true, false, ControllerNiente},
		{VolutoDorme, NodoDorme, true, false, ControllerNiente},
		{VolutoDorme, NodoServeSveglia, true, false, ControllerRialza},
		{VolutoDorme, NodoAttivo, true, false, ControllerRialza},
		{VolutoSveglio, NodoServeSveglia, false, false, ControllerRialza}, // sveglia a metà
		{VolutoSveglio, NodoServeSveglia, false, true, ControllerNiente},
		{VolutoSveglio, NodoSveglio, false, true, ControllerNiente},
		{VolutoDorme, NodoSconosciuto, false, false, ControllerAbbassa},
		// fenvixd aggiorna la memoria attiva mentre la sandbox dorme: niente nuovo ridimensionamento, perché il
		// kubelet riscriverebbe memory.swap.max = 0 e fenvixd (nodo=dorme) non lo rimetterebbe
		{VolutoDorme, NodoDorme, false, false, ControllerNiente},
		// fenvixd ha svegliato da solo (sveglia anticipata): le richieste devono tornare su
		{VolutoDorme, NodoSveglio, true, false, ControllerRialza},
	}
	for _, c := range casi {
		if got := DecidiController(c.voluto, c.nodo, c.giu, c.su); got != c.atteso {
			t.Errorf("DecidiController(%q,%q,giu=%v,su=%v) = %v, atteso %v", c.voluto, c.nodo, c.giu, c.su, got, c.atteso)
		}
	}
}

func TestDecidiNodo(t *testing.T) {
	casi := []struct {
		voluto  Voluto
		nodo    Nodo
		attuato bool
		atteso  AzioneNodo
	}{
		{VolutoDorme, NodoFermo, false, NodoAspettaKubelet}, // la regola contro la gara con il kubelet
		{VolutoDorme, NodoFermo, true, NodoLibera},
		{VolutoDorme, NodoDorme, true, NodoNiente},
		{VolutoDorme, NodoServeSveglia, true, NodoNiente},
		{VolutoSveglio, NodoDorme, false, NodoRichiama},
		{VolutoSveglio, NodoServeSveglia, true, NodoRichiama},
		{VolutoSveglio, NodoSveglio, true, NodoNiente},
		{"", NodoFermo, true, NodoNiente},
	}
	for _, c := range casi {
		if got := DecidiNodo(c.voluto, c.nodo, c.attuato); got != c.atteso {
			t.Errorf("DecidiNodo(%q,%q,%v) = %v, atteso %v", c.voluto, c.nodo, c.attuato, got, c.atteso)
		}
	}
}

func pod(req, lim string, stato *corev1.ResourceRequirements) *corev1.Pod {
	r := corev1.ResourceRequirements{Requests: corev1.ResourceList{}, Limits: corev1.ResourceList{}}
	if req != "" {
		r.Requests[corev1.ResourceMemory] = resource.MustParse(req)
	}
	if lim != "" {
		r.Limits[corev1.ResourceMemory] = resource.MustParse(lim)
	}
	p := &corev1.Pod{ObjectMeta: metav1.ObjectMeta{Annotations: map[string]string{}},
		Spec: corev1.PodSpec{Containers: []corev1.Container{{Name: "c", Resources: r}}}}
	if stato != nil {
		p.Status.ContainerStatuses = []corev1.ContainerStatus{{Name: "c", Resources: stato}}
	}
	return p
}

func TestAttuato(t *testing.T) {
	mem := func(req, lim string) *corev1.ResourceRequirements {
		r := &corev1.ResourceRequirements{Requests: corev1.ResourceList{}, Limits: corev1.ResourceList{}}
		if req != "" {
			r.Requests[corev1.ResourceMemory] = resource.MustParse(req)
		}
		if lim != "" {
			r.Limits[corev1.ResourceMemory] = resource.MustParse(lim)
		}
		return r
	}
	casi := []struct {
		nome string
		p    *corev1.Pod
		ok   bool
	}{
		{"senza stato", pod("256Mi", "", nil), false},
		{"stato vecchio", pod("256Mi", "", mem("1Gi", "")), false},
		{"uguale", pod("256Mi", "", mem("256Mi", "")), true},
		{"uguale in altra unità", pod("1Gi", "", mem("1024Mi", "")), true},
		{"limite non applicato", pod("256Mi", "256Mi", mem("256Mi", "1Gi")), false},
		{"limite applicato", pod("256Mi", "256Mi", mem("256Mi", "256Mi")), true},
		{"limite sparito nello stato", pod("256Mi", "256Mi", mem("256Mi", "")), false},
	}
	for _, c := range casi {
		if got := Attuato(c.p); got != c.ok {
			t.Errorf("%s: Attuato = %v, atteso %v", c.nome, got, c.ok)
		}
	}
}

func TestOriginaliAndataERitorno(t *testing.T) {
	p := pod("1Gi", "2Gi", nil)
	s, err := ScriviOriginali(OriginaliDa(p))
	if err != nil {
		t.Fatal(err)
	}
	p.Annotations[ChiaveOriginali] = s
	o, err := LeggiOriginali(p)
	if err != nil {
		t.Fatal(err)
	}
	if o["c"].Richiesta != "1Gi" || o["c"].Limite != "2Gi" {
		t.Fatalf("originali letti male: %+v", o)
	}
	p.Annotations[ChiaveOriginali] = `{"c":{"richiesta":"tanta"}}`
	if _, err := LeggiOriginali(p); err == nil {
		t.Fatal("una quantità sbagliata deve dare errore")
	}
	p.Annotations[ChiaveOriginali] = `non json`
	if _, err := LeggiOriginali(p); err == nil {
		t.Fatal("un json sbagliato deve dare errore")
	}
}

func TestLetturaValoriSconosciuti(t *testing.T) {
	p := pod("1Gi", "", nil)
	p.Annotations[ChiaveVoluto] = "boh"
	p.Annotations[ChiaveNodo] = "boh"
	if LeggiVoluto(p) != "" || LeggiNodo(p) != NodoSconosciuto {
		t.Fatal("un valore sconosciuto deve valere come assente")
	}
}
