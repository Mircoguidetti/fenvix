/* Solo per le prove: conta la memoria presa e non resa, la dà piena di numeri a caso e fa fallire la richiesta numero
 * `fnx_prova_memoria` (1 = la prossima; 0 = nessuna); con `fnx_prova_finita` a 1 falliscono anche tutte quelle dopo.
 * Allo stesso modo `fnx_prova_scrive` è la fwrite che scrive un byte di meno, una volta sola. */
#include <malloc.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>
void *__real_malloc(size_t n);
void *__real_calloc(size_t n, size_t m);
void *__real_realloc(void *p, size_t n);
void __real_free(void *p);
void *__wrap_malloc(size_t n);
void *__wrap_calloc(size_t n, size_t m);
void *__wrap_realloc(void *p, size_t n);
void __wrap_free(void *p);
size_t __real_fwrite(const void *p, size_t n, size_t m, FILE *f);
size_t __wrap_fwrite(const void *p, size_t n, size_t m, FILE *f);
long fnx_prova_memoria, fnx_prova_vive, fnx_prova_finita, fnx_prova_scrive;
static int no(void) {
  if (fnx_prova_memoria && !--fnx_prova_memoria) {
    fnx_prova_finita *= 2;
    return 1;
  }
  return fnx_prova_finita == 2;
}
void *__wrap_malloc(size_t n) {
  void *p = no() ? NULL : __real_malloc(n);
  if (p) memset(p, 0xa5, n);
  fnx_prova_vive += p != NULL;
  return p;
}
void *__wrap_calloc(size_t n, size_t m) {
  void *p = no() ? NULL : __real_calloc(n, m);
  fnx_prova_vive += p != NULL;
  return p;
}
void *__wrap_realloc(void *p, size_t n) {
  size_t prima = p ? malloc_usable_size(p) : 0;
  char *q = no() ? NULL : __real_realloc(p, n);
  if (q && n > prima) memset(q + prima, 0xa5, n - prima);
  fnx_prova_vive += q && !p;
  return q;
}
void __wrap_free(void *p) {
  fnx_prova_vive -= p != NULL;
  __real_free(p);
}
size_t __wrap_fwrite(const void *p, size_t n, size_t m, FILE *f) {
  return __real_fwrite(p, n, m - (fnx_prova_scrive && !--fnx_prova_scrive), f);
}
