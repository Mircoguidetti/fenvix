/* Only for the tests: counts the memory taken and not given back, hands it out full of junk and makes request number
 * `fnx_test_alloc` fail (1 = the next one; 0 = none); with `fnx_test_exhausted` at 1 all those after it fail too.
 * In the same way `fnx_test_write` is the fwrite that writes one byte less, once only. */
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
long fnx_test_alloc, fnx_test_live, fnx_test_exhausted, fnx_test_write;
static int refuse(void) {
  if (fnx_test_alloc && !--fnx_test_alloc) {
    fnx_test_exhausted *= 2;
    return 1;
  }
  return fnx_test_exhausted == 2;
}
void *__wrap_malloc(size_t n) {
  void *p = refuse() ? NULL : __real_malloc(n);
  if (p) memset(p, 0xa5, n);
  fnx_test_live += p != NULL;
  return p;
}
void *__wrap_calloc(size_t n, size_t m) {
  void *p = refuse() ? NULL : __real_calloc(n, m);
  fnx_test_live += p != NULL;
  return p;
}
void *__wrap_realloc(void *p, size_t n) {
  size_t before = p ? malloc_usable_size(p) : 0;
  char *q = refuse() ? NULL : __real_realloc(p, n);
  if (q && n > before) memset(q + before, 0xa5, n - before);
  fnx_test_live += q && !p;
  return q;
}
void __wrap_free(void *p) {
  fnx_test_live -= p != NULL;
  __real_free(p);
}
size_t __wrap_fwrite(const void *p, size_t n, size_t m, FILE *f) {
  return __real_fwrite(p, n, m - (fnx_test_write && !--fnx_test_write), f);
}
