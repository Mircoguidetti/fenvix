/* Fase 3a, revisione dei risultati (08/08b): quanto costa una barriera fra N thread dell'host con pthread_barrier (i
 * thread dormono, come M8 in misura/misura.c) e con un'attesa attiva (i thread girano su un contatore). Serve a dire
 * quanto il modo con l'host dipende da come è scritta la barriera. Gira su qualsiasi Linux, senza FPGA.
 * Uso: gcc -O2 -pthread -o barriera banco/barriera.c && ./barriera [thread] [barriere]
 * Stampa: FNX|BARRIERA|tipo=...|thread=N|barriere=B|ns_per_barriera=X */
#define _GNU_SOURCE
#include <pthread.h>
#include <sched.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static int N = 4;
static long B = 100000;
static pthread_barrier_t pb;
static _Atomic long arrivati;
static _Atomic long giro;

static void fissa(int i) {
  cpu_set_t s; CPU_ZERO(&s); CPU_SET(i % CPU_SETSIZE, &s);
  pthread_setaffinity_np(pthread_self(), sizeof s, &s);
}

/* barriera ad attesa attiva con senso che cambia a ogni giro */
static void attiva(long *mio) {
  long g = *mio;
  if (atomic_fetch_add(&arrivati, 1) == N - 1) { atomic_store(&arrivati, 0); atomic_store(&giro, g + 1); }
  else while (atomic_load_explicit(&giro, memory_order_acquire) == g) __builtin_ia32_pause();
  *mio = g + 1;
}

static int tipo;  /* 0 pthread, 1 attiva */
static void *corpo(void *a) {
  int i = (int)(long)a; long mio = 0; fissa(i);
  for (long k = 0; k < B; k++) { if (tipo == 0) pthread_barrier_wait(&pb); else attiva(&mio); }
  return NULL;
}

static double ns(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e9 + t.tv_nsec; }

int main(int argc, char **argv) {
  if (argc > 1) N = atoi(argv[1]);
  if (argc > 2) B = atol(argv[2]);
  if (N < 2 || N > 256 || B < 1) { fprintf(stderr, "uso: barriera [thread 2-256] [barriere]\n"); return 2; }
  pthread_t t[256];
  for (tipo = 0; tipo < 2; tipo++) {
    pthread_barrier_init(&pb, NULL, N); atomic_store(&arrivati, 0); atomic_store(&giro, 0);
    double t0 = ns();
    for (long i = 0; i < N; i++) pthread_create(&t[i], NULL, corpo, (void *)i);
    for (int i = 0; i < N; i++) pthread_join(t[i], NULL);
    double dt = ns() - t0;
    pthread_barrier_destroy(&pb);
    printf("FNX|BARRIERA|tipo=%s|thread=%d|barriere=%ld|ns_per_barriera=%.0f\n", tipo ? "attiva" : "pthread", N, B, dt / B);
  }
  return 0;
}
