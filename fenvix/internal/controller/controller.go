// Package controller è il fenvix-controller: abbassa la memoria riservata delle sandbox ferme e la rialza
// prima che si sveglino. Scrive solo le sue chiavi (stato.ChiaveVoluto, stato.ChiaveOriginali) e le richieste
// del pod, tramite il sottoresource resize (ridimensionamento in place, GA in Kubernetes 1.35).
//
// Limite di questa versione: agisce solo sui pod Burstable. Per un pod Guaranteed il limite va abbassato
// insieme alla richiesta, e il kubelet salta l'abbassamento del limite se l'uso è sopra il nuovo limite: l'ordine
// "prima ridimensiona, poi libera" non funziona. Per quei pod serve l'ordine inverso (prima libera, poi
// ridimensiona): da progettare nella macchina a stati prima di attivarlo.
package controller

import (
	"context"
	"encoding/json"
	"fmt"

	corev1 "k8s.io/api/core/v1"
	"k8s.io/apimachinery/pkg/api/resource"
	ctrl "sigs.k8s.io/controller-runtime"
	"sigs.k8s.io/controller-runtime/pkg/builder"
	"sigs.k8s.io/controller-runtime/pkg/client"
	"sigs.k8s.io/controller-runtime/pkg/log"
	"sigs.k8s.io/controller-runtime/pkg/predicate"

	"github.com/Mircoguidetti/fenvix/fenvix/internal/stato"
)

// Riconciliatore guarda i pod sandbox e applica la metà controller della macchina a stati.
type Riconciliatore struct {
	client.Client
	// Minimo è la richiesta più bassa che il controller mette (default 64Mi).
	Minimo resource.Quantity
}

// Registra il controller nel manager, solo per i pod con l'etichetta sandbox.
func (r *Riconciliatore) Registra(mgr ctrl.Manager) error {
	if r.Minimo.IsZero() {
		r.Minimo = resource.MustParse("64Mi")
	}
	soloSandbox := predicate.NewPredicateFuncs(func(o client.Object) bool {
		return o.GetLabels()[stato.EtichettaSandbox] == "true"
	})
	return ctrl.NewControllerManagedBy(mgr).
		For(&corev1.Pod{}, builder.WithPredicates(soloSandbox)).
		Named("fenvix-sandbox").
		Complete(r)
}

// Reconcile decide e fa una sola azione per volta; l'evento successivo porta al passo dopo.
func (r *Riconciliatore) Reconcile(ctx context.Context, req ctrl.Request) (ctrl.Result, error) {
	l := log.FromContext(ctx)
	var p corev1.Pod
	if err := r.Get(ctx, req.NamespacedName, &p); err != nil {
		return ctrl.Result{}, client.IgnoreNotFound(err)
	}
	if p.DeletionTimestamp != nil || p.Labels[stato.EtichettaSandbox] != "true" {
		return ctrl.Result{}, nil
	}
	if p.Status.QOSClass != corev1.PodQOSBurstable {
		l.V(1).Info("pod non Burstable: non gestito in questa versione", "qos", p.Status.QOSClass)
		return ctrl.Result{}, nil
	}

	originali, err := stato.LeggiOriginali(&p)
	if err != nil {
		return ctrl.Result{}, err // annotazione rovinata: non si tocca il pod
	}
	if originali == nil {
		originali = stato.OriginaliDa(&p)
	}
	bassi, err := r.richiesteBasse(&p, originali)
	if err != nil {
		l.Info("niente abbassamento", "motivo", err.Error())
	}
	voluto, nodo := stato.LeggiVoluto(&p), stato.LeggiNodo(&p)
	giu := bassi != nil && specUguale(&p, bassi)
	su := specUguale(&p, originali)

	switch a := stato.DecidiController(voluto, nodo, giu, su); a {
	case stato.ControllerAbbassa:
		if bassi == nil {
			return ctrl.Result{}, nil
		}
		// 1) prima le annotazioni (voluto + originali): un riavvio a metà riprende da qui
		if voluto != stato.VolutoDorme || p.Annotations[stato.ChiaveOriginali] == "" {
			if err := r.annota(ctx, &p, stato.VolutoDorme, originali); err != nil {
				return ctrl.Result{}, err
			}
		}
		// 2) poi il ridimensionamento
		l.Info("abbassa le richieste", "pod", req.NamespacedName)
		return ctrl.Result{}, r.ridimensiona(ctx, &p, bassi)
	case stato.ControllerRialza:
		// 1) prima le richieste: la sandbox deve riavere la sua memoria riservata
		if !su {
			l.Info("rialza le richieste", "pod", req.NamespacedName)
			if err := r.ridimensiona(ctx, &p, originali); err != nil {
				return ctrl.Result{}, err
			}
		}
		// 2) poi voluto=sveglio: fenvixd richiama la memoria
		return ctrl.Result{}, r.annota(ctx, &p, stato.VolutoSveglio, originali)
	}
	return ctrl.Result{}, nil
}

// richiesteBasse calcola le richieste da mettere: per ogni container la memoria attiva riportata da fenvixd,
// mai sotto il minimo e mai sopra la richiesta originale. Il limite non cambia. Senza la memoria attiva di
// fenvixd non si abbassa niente.
func (r *Riconciliatore) richiesteBasse(p *corev1.Pod, orig stato.Originali) (stato.Originali, error) {
	s, ok := p.Annotations[stato.ChiaveMemoriaAttiva]
	if !ok {
		return nil, fmt.Errorf("manca %s", stato.ChiaveMemoriaAttiva)
	}
	var attiva map[string]int64
	if err := json.Unmarshal([]byte(s), &attiva); err != nil {
		return nil, fmt.Errorf("%s illeggibile: %w", stato.ChiaveMemoriaAttiva, err)
	}
	bassi := stato.Originali{}
	for nome, m := range orig {
		if m.Richiesta == "" {
			bassi[nome] = m // nessuna richiesta di memoria: niente da abbassare
			continue
		}
		a, ok := attiva[nome]
		if !ok {
			return nil, fmt.Errorf("memoria attiva assente per il container %s", nome)
		}
		if a < 0 {
			return nil, fmt.Errorf("memoria attiva negativa per il container %s", nome)
		}
		nuova := resource.NewQuantity(max(a, r.Minimo.Value()), resource.BinarySI)
		o := resource.MustParse(m.Richiesta)
		if nuova.Cmp(o) > 0 {
			nuova = &o
		}
		bassi[nome] = stato.Memoria{Richiesta: nuova.String(), Limite: m.Limite}
	}
	return bassi, nil
}

// specUguale dice se la spec ha già richieste e limiti di memoria di m.
func specUguale(p *corev1.Pod, m stato.Originali) bool {
	for _, c := range p.Spec.Containers {
		want, ok := m[c.Name]
		if !ok {
			return false
		}
		if !uguale(c.Resources.Requests, want.Richiesta) || !uguale(c.Resources.Limits, want.Limite) {
			return false
		}
	}
	return true
}

func uguale(l corev1.ResourceList, s string) bool {
	q, ok := l[corev1.ResourceMemory]
	if s == "" {
		return !ok
	}
	return ok && q.Cmp(resource.MustParse(s)) == 0
}

func (r *Riconciliatore) annota(ctx context.Context, p *corev1.Pod, v stato.Voluto, o stato.Originali) error {
	s, err := stato.ScriviOriginali(o)
	if err != nil {
		return err
	}
	prima := p.DeepCopy()
	if p.Annotations == nil {
		p.Annotations = map[string]string{}
	}
	p.Annotations[stato.ChiaveVoluto] = string(v)
	p.Annotations[stato.ChiaveOriginali] = s
	return r.Patch(ctx, p, client.MergeFrom(prima))
}

func (r *Riconciliatore) ridimensiona(ctx context.Context, p *corev1.Pod, m stato.Originali) error {
	nuovo := p.DeepCopy()
	for i := range nuovo.Spec.Containers {
		c := &nuovo.Spec.Containers[i]
		want := m[c.Name]
		for _, coppia := range []struct {
			l *corev1.ResourceList
			s string
		}{{&c.Resources.Requests, want.Richiesta}, {&c.Resources.Limits, want.Limite}} {
			if coppia.s == "" {
				if *coppia.l != nil {
					delete(*coppia.l, corev1.ResourceMemory)
				}
				continue
			}
			if *coppia.l == nil {
				*coppia.l = corev1.ResourceList{}
			}
			(*coppia.l)[corev1.ResourceMemory] = resource.MustParse(coppia.s)
		}
	}
	if err := r.SubResource("resize").Update(ctx, nuovo); err != nil {
		return fmt.Errorf("ridimensionamento di %s/%s: %w", p.Namespace, p.Name, err)
	}
	return nil
}
