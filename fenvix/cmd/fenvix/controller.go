package main

import (
	"flag"

	"k8s.io/apimachinery/pkg/api/resource"
	ctrl "sigs.k8s.io/controller-runtime"
	"sigs.k8s.io/controller-runtime/pkg/log/zap"

	"github.com/Mircoguidetti/fenvix/fenvix/internal/controller"
)

func avviaController(args []string) error {
	f := flag.NewFlagSet("controller", flag.ContinueOnError)
	minimo := f.String("minimo", "64Mi", "richiesta di memoria più bassa che il controller mette")
	if err := f.Parse(args); err != nil {
		return err
	}
	q, err := resource.ParseQuantity(*minimo)
	if err != nil {
		return err
	}
	ctrl.SetLogger(zap.New())
	mgr, err := ctrl.NewManager(ctrl.GetConfigOrDie(), ctrl.Options{})
	if err != nil {
		return err
	}
	if err := (&controller.Riconciliatore{Client: mgr.GetClient(), Minimo: q}).Registra(mgr); err != nil {
		return err
	}
	return mgr.Start(ctrl.SetupSignalHandler())
}
