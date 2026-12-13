package controller

import (
	"testing"

	corev1 "k8s.io/api/core/v1"
	"k8s.io/apimachinery/pkg/api/resource"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"

	"github.com/Mircoguidetti/fenvix/fenvix/internal/stato"
)

func podConAttiva(attiva string) *corev1.Pod {
	p := &corev1.Pod{ObjectMeta: metav1.ObjectMeta{Annotations: map[string]string{}},
		Spec: corev1.PodSpec{Containers: []corev1.Container{
			{Name: "c", Resources: corev1.ResourceRequirements{
				Requests: corev1.ResourceList{corev1.ResourceMemory: resource.MustParse("1Gi")},
				Limits:   corev1.ResourceList{corev1.ResourceMemory: resource.MustParse("2Gi")}}},
			{Name: "senza"}, // container senza richiesta di memoria
		}}}
	if attiva != "" {
		p.Annotations[stato.ChiaveMemoriaAttiva] = attiva
	}
	return p
}

func TestRichiesteBasse(t *testing.T) {
	r := &Riconciliatore{Minimo: resource.MustParse("64Mi")}
	casi := []struct {
		attiva string
		errore bool
		atteso string
	}{
		{"", true, ""},
		{"{rotto", true, ""},
		{`{"altro":1}`, true, ""},
		{`{"c":-5}`, true, ""},
		{`{"c":104857600}`, false, "100Mi"},
		{`{"c":1}`, false, "64Mi"},
		{`{"c":5368709120}`, false, "1Gi"},
	}
	for _, c := range casi {
		p := podConAttiva(c.attiva)
		b, err := r.richiesteBasse(p, stato.OriginaliDa(p))
		if (err != nil) != c.errore {
			t.Errorf("%s: errore %v", c.attiva, err)
			continue
		}
		if err != nil {
			continue
		}
		if b["c"].Richiesta != c.atteso || b["c"].Limite != "2Gi" || b["senza"] != (stato.Memoria{}) {
			t.Errorf("%s: %+v", c.attiva, b)
		}
	}
}

func TestSpecUguale(t *testing.T) {
	p := podConAttiva("")
	o := stato.OriginaliDa(p)
	if !specUguale(p, o) {
		t.Fatal("la spec deve essere uguale ai suoi originali")
	}
	o["c"] = stato.Memoria{Richiesta: "1024Mi", Limite: "2Gi"}
	if !specUguale(p, o) {
		t.Fatal("1024Mi è uguale a 1Gi")
	}
	o["c"] = stato.Memoria{Richiesta: "512Mi", Limite: "2Gi"}
	if specUguale(p, o) {
		t.Fatal("512Mi non è uguale a 1Gi")
	}
	delete(o, "c")
	if specUguale(p, o) {
		t.Fatal("un container mancante non è uguale")
	}
}
