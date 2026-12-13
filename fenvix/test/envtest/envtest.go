// Package envtest avvia un apiserver Kubernetes 1.35 vero (kube-apiserver + etcd, scaricati da setup-envtest
// nella cartella .envtest del modulo) e offre un "kubelet finto" per le prove del controller.
package envtest

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"testing"

	corev1 "k8s.io/api/core/v1"
	"k8s.io/client-go/rest"
	"sigs.k8s.io/controller-runtime/pkg/client"
	"sigs.k8s.io/controller-runtime/pkg/envtest"
)

// VersioneKubernetes è la versione fissata dei binari dell'apiserver.
const VersioneKubernetes = "1.35.0"

// Avvia l'apiserver. Se i binari mancano la prova fallisce (un salto è un fallimento): si scaricano con
// "make envtest".
func Avvia(t *testing.T) *rest.Config {
	t.Helper()
	dir := os.Getenv("KUBEBUILDER_ASSETS")
	if dir == "" {
		_, qui, _, _ := runtime.Caller(0)
		dir = filepath.Join(filepath.Dir(qui), "..", "..", ".envtest", "k8s", VersioneKubernetes+"-"+runtime.GOOS+"-"+runtime.GOARCH)
	}
	if _, err := os.Stat(filepath.Join(dir, "kube-apiserver")); err != nil {
		t.Fatalf("binari dell'apiserver assenti in %s (lancia: make envtest): %v", dir, err)
	}
	e := &envtest.Environment{BinaryAssetsDirectory: dir}
	cfg, err := e.Start()
	if err != nil {
		t.Fatalf("avvio dell'apiserver: %v", err)
	}
	t.Cleanup(func() {
		if err := e.Stop(); err != nil {
			t.Errorf("arresto dell'apiserver: %v", err)
		}
	})
	return cfg
}

// Attua fa quello che fa il kubelet dopo che il runtime ha applicato un ridimensionamento: copia richieste e
// limiti della spec in status.containerStatuses[].resources.
func Attua(ctx context.Context, c client.Client, p *corev1.Pod) error {
	if err := c.Get(ctx, client.ObjectKeyFromObject(p), p); err != nil {
		return err
	}
	var stati []corev1.ContainerStatus
	for _, ct := range p.Spec.Containers {
		r := ct.Resources.DeepCopy()
		stati = append(stati, corev1.ContainerStatus{
			Name: ct.Name, Ready: true, Image: ct.Image, ImageID: "finto",
			ContainerID: "containerd://" + ct.Name + "-id",
			Resources:   r,
			State:       corev1.ContainerState{Running: &corev1.ContainerStateRunning{}},
		})
	}
	p.Status.Phase = corev1.PodRunning
	p.Status.ContainerStatuses = stati
	if err := c.Status().Update(ctx, p); err != nil {
		return fmt.Errorf("stato finto del pod: %w", err)
	}
	return nil
}
