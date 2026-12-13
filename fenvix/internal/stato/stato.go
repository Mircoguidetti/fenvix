// Package stato è l'unico posto che conosce le chiavi di annotazione di fenvix e la macchina a stati
// di una sandbox. Ogni chiave ha un solo scrittore:
//
//   - fenvix.io/voluto, fenvix.io/richieste-originali: solo il controller;
//   - fenvix.io/nodo, fenvix.io/memoria-attiva: solo fenvixd sul nodo.
//
// Regola che evita la gara con il kubelet (rilievo critico della revisione tecnica): il kubelet, a ogni
// ridimensionamento, riscrive memory.swap.max del container (configureContainerSwapResources). Quindi fenvixd
// scrive memory.swap.max e libera la memoria solo DOPO che il kubelet ha applicato le richieste nuove, cioè quando
// status.containerStatuses[].resources mostra le stesse richieste della spec (vedi Attuato).
package stato

import (
	"encoding/json"
	"fmt"

	corev1 "k8s.io/api/core/v1"
	"k8s.io/apimachinery/pkg/api/resource"
)

// Chiavi di etichetta e annotazione.
const (
	EtichettaSandbox    = "fenvix.io/sandbox" // valore "true": il pod è una sandbox gestita
	ChiaveVoluto        = "fenvix.io/voluto"  // scrittore: controller
	ChiaveOriginali     = "fenvix.io/richieste-originali"
	ChiaveNodo          = "fenvix.io/nodo" // scrittore: fenvixd
	ChiaveMemoriaAttiva = "fenvix.io/memoria-attiva"
)

// Voluto è lo stato che il controller vuole per la sandbox.
type Voluto string

const (
	VolutoSveglio Voluto = "sveglio"
	VolutoDorme   Voluto = "dorme"
)

// Nodo è lo stato che fenvixd riporta dal nodo.
type Nodo string

const (
	NodoAttivo       Nodo = "attivo"        // lavora
	NodoFermo        Nodo = "fermo"         // aspetta: si può addormentare
	NodoDorme        Nodo = "dorme"         // memoria liberata
	NodoServeSveglia Nodo = "serve-sveglia" // segnale o traffico: va svegliata
	NodoSveglio      Nodo = "sveglio"       // memoria richiamata
	NodoSconosciuto  Nodo = ""
)

// AzioneController è quello che il controller deve fare su un pod.
type AzioneController int

const (
	ControllerNiente  AzioneController = iota
	ControllerAbbassa                  // scrivi voluto=dorme + originali, poi richieste giù
	ControllerRialza                   // richieste su, poi voluto=sveglio
)

func (a AzioneController) String() string {
	return [...]string{"niente", "abbassa", "rialza"}[a]
}

// DecidiController è la metà della macchina a stati che spetta al controller. È una funzione pura.
// richiesteGiu dice se le richieste nella spec sono già quelle basse; richiesteSu se sono già le originali.
func DecidiController(voluto Voluto, nodo Nodo, richiesteGiu, richiesteSu bool) AzioneController {
	switch {
	case (nodo == NodoServeSveglia || nodo == NodoAttivo || nodo == NodoSveglio) && voluto == VolutoDorme:
		// sveglia chiesta da fenvixd, sveglia anticipata già fatta da fenvixd, o sandbox tornata attiva.
		return ControllerRialza
	case voluto == VolutoDorme && !richiesteGiu && (nodo == NodoFermo || nodo == NodoSconosciuto):
		// voluto già scritto ma il ridimensionamento non è avvenuto (per esempio un riavvio a metà): si riprova.
		// Mai quando nodo=dorme: un nuovo ridimensionamento farebbe riscrivere al kubelet memory.swap.max = 0
		// dopo che fenvixd ha già liberato, e fenvixd non lo rimetterebbe.
		return ControllerAbbassa
	case nodo == NodoFermo && voluto != VolutoDorme:
		return ControllerAbbassa
	case voluto == VolutoSveglio && !richiesteSu:
		// sveglia a metà: le richieste non sono ancora tornate.
		return ControllerRialza
	}
	return ControllerNiente
}

// AzioneNodo è quello che fenvixd deve fare sul cgroup.
type AzioneNodo int

const (
	NodoNiente         AzioneNodo = iota
	NodoAspettaKubelet            // voluto=dorme ma il kubelet non ha ancora applicato: non toccare swap.max
	NodoLibera                    // scrivi memory.swap.max, poi libera la memoria a pezzi, poi nodo=dorme
	NodoRichiama                  // MADV_WILLNEED, poi nodo=sveglio
)

func (a AzioneNodo) String() string {
	return [...]string{"niente", "aspetta-kubelet", "libera", "richiama"}[a]
}

// DecidiNodo è la metà della macchina a stati che spetta a fenvixd. È una funzione pura.
// attuato dice se il kubelet ha applicato le richieste della spec (Attuato).
func DecidiNodo(voluto Voluto, nodo Nodo, attuato bool) AzioneNodo {
	switch {
	case voluto == VolutoDorme && nodo != NodoDorme && nodo != NodoServeSveglia:
		if !attuato {
			return NodoAspettaKubelet
		}
		return NodoLibera
	case voluto == VolutoSveglio && (nodo == NodoDorme || nodo == NodoServeSveglia):
		return NodoRichiama
	}
	return NodoNiente
}

// LeggiVoluto e LeggiNodo leggono le annotazioni; un valore sconosciuto vale come assente.
func LeggiVoluto(p *corev1.Pod) Voluto {
	switch v := Voluto(p.Annotations[ChiaveVoluto]); v {
	case VolutoSveglio, VolutoDorme:
		return v
	}
	return ""
}

func LeggiNodo(p *corev1.Pod) Nodo {
	switch n := Nodo(p.Annotations[ChiaveNodo]); n {
	case NodoAttivo, NodoFermo, NodoDorme, NodoServeSveglia, NodoSveglio:
		return n
	}
	return NodoSconosciuto
}

// Originali sono le richieste e i limiti di memoria di ogni container prima dell'abbassamento.
type Originali map[string]Memoria

// Memoria di un container: richiesta e limite (vuoto = assente).
type Memoria struct {
	Richiesta string `json:"richiesta,omitempty"`
	Limite    string `json:"limite,omitempty"`
}

// ScriviOriginali e LeggiOriginali convertono da e verso l'annotazione.
func ScriviOriginali(o Originali) (string, error) {
	b, err := json.Marshal(o)
	return string(b), err
}

func LeggiOriginali(p *corev1.Pod) (Originali, error) {
	s, ok := p.Annotations[ChiaveOriginali]
	if !ok {
		return nil, nil
	}
	var o Originali
	if err := json.Unmarshal([]byte(s), &o); err != nil {
		return nil, fmt.Errorf("annotazione %s illeggibile: %w", ChiaveOriginali, err)
	}
	for nome, m := range o {
		for _, q := range []string{m.Richiesta, m.Limite} {
			if q == "" {
				continue
			}
			if _, err := resource.ParseQuantity(q); err != nil {
				return nil, fmt.Errorf("annotazione %s, container %s: %w", ChiaveOriginali, nome, err)
			}
		}
	}
	return o, nil
}

// OriginaliDa legge le richieste e i limiti di memoria attuali della spec.
func OriginaliDa(p *corev1.Pod) Originali {
	o := Originali{}
	for _, c := range p.Spec.Containers {
		var m Memoria
		if q, ok := c.Resources.Requests[corev1.ResourceMemory]; ok {
			m.Richiesta = q.String()
		}
		if q, ok := c.Resources.Limits[corev1.ResourceMemory]; ok {
			m.Limite = q.String()
		}
		o[c.Name] = m
	}
	return o
}

// Attuato dice se il kubelet ha applicato a ogni container le richieste e i limiti di memoria della spec.
// Il kubelet scrive status.containerStatuses[].resources solo dopo che il runtime ha applicato il cambio
// (setActuatedContainerResources dopo UpdateContainerResources, kubelet v1.35.0), e lo fa dopo aver riscritto
// memory.swap.max. Un container senza stato o senza resources nello stato vale come non attuato.
func Attuato(p *corev1.Pod) bool {
	stati := map[string]*corev1.ResourceRequirements{}
	for i := range p.Status.ContainerStatuses {
		cs := &p.Status.ContainerStatuses[i]
		stati[cs.Name] = cs.Resources
	}
	for _, c := range p.Spec.Containers {
		r, ok := stati[c.Name]
		if !ok || r == nil {
			return false
		}
		if !ugualeMemoria(c.Resources.Requests, r.Requests) || !ugualeMemoria(c.Resources.Limits, r.Limits) {
			return false
		}
	}
	return true
}

func ugualeMemoria(a, b corev1.ResourceList) bool {
	qa, oka := a[corev1.ResourceMemory]
	qb, okb := b[corev1.ResourceMemory]
	if oka != okb {
		return false
	}
	return !oka || qa.Cmp(qb) == 0
}
