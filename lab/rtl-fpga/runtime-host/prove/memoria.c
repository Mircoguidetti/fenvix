/* Solo per le prove: conta la memoria presa e non resa, la dà piena di numeri a caso e fa fallire la richiesta numero
 * `fnx_prova_memoria` (1 = la prossima; 0 = nessuna). */
#include <malloc.h>
#include <stddef.h>
#include <string.h>
void *__real_malloc(size_t n);
void *__real_calloc(size_t n, size_t m);
void *__real_realloc(void *p, size_t n);
void __real_free(void *p);
void *__wrap_malloc(size_t n);
void *__wrap_calloc(size_t n, size_t m);
void *__wrap_realloc(void *p, size_t n);
void __wrap_free(void *p);
long fnx_prova_memoria, fnx_prova_vive;
static int no(void) { return fnx_prova_memoria && !--fnx_prova_memoria; }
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
