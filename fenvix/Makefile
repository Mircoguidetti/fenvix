# Prove di fenvix in tre livelli. Un livello che non può girare fallisce (mai un verde finto).
GO ?= go
export GOTOOLCHAIN := go1.25.0
ENVTEST_DIR := $(CURDIR)/.envtest
KUBE := 1.35.0
SETUP_ENVTEST := sigs.k8s.io/controller-runtime/tools/setup-envtest@v0.24.1

.PHONY: build prove prove-kernel prove-api prove-tutte envtest

build:
	$(GO) build -o bin/fenvix ./cmd/fenvix

prove:
	$(GO) vet ./...
	$(GO) test -count=1 ./...

# root: congelamento v1/v2 su cgroup creati dalla prova (regole di CLAUDE.md)
prove-kernel:
	$(GO) test -tags kernel -count=1 ./internal/cgroup/

envtest:
	GOBIN=$(ENVTEST_DIR)/bin GOTOOLCHAIN=auto $(GO) install $(SETUP_ENVTEST)
	$(ENVTEST_DIR)/bin/setup-envtest use $(KUBE) --bin-dir $(ENVTEST_DIR) -p path

prove-api:
	$(GO) vet -tags api ./...
	$(GO) test -tags api -count=1 ./internal/controller/

prove-tutte: prove prove-kernel prove-api
