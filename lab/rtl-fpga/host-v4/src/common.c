/* Errors, memory and warnings. */
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "internal.h"

int v4_fail(fnx_v4 *v, int code, const char *f, ...) {
  va_list a;
  va_start(a, f);
  vsnprintf(v->err, FNX_TEXT, f, a);
  va_end(a);
  return code;
}

void *v4_new(fnx_v4 *v, struct pool *p, size_t n, size_t size) {
  struct block *b = n <= (SIZE_MAX / 2 - sizeof *b) / size ? calloc(1, sizeof *b + n * size) : NULL;
  if (!b) return v4_fail(v, FNXRT_EMEMORY, "host memory exhausted"), NULL;
  b->next = p->first;
  p->first = b;
  return b->x;
}
void v4_free_pool(struct pool *p) {
  while (p->first) {
    struct block *b = p->first;
    p->first = b->next;
    free(b);
  }
}

int v4_warn(fnx_v4 *v, const char *f, ...) {
  va_list a;
  int n;
  va_start(a, f);
  n = vsnprintf(NULL, 0, f, a);
  va_end(a);
  if (v->nwarnings + (size_t)n + 2 > v->cwarnings) {
    size_t cap = 2 * (v->nwarnings + (size_t)n + 2);
    char *t = realloc(v->warnings, cap);
    if (!t) return v4_fail(v, FNXRT_EMEMORY, "host memory exhausted");
    v->warnings = t;
    v->cwarnings = cap;
  }
  va_start(a, f);
  vsnprintf(v->warnings + v->nwarnings, (size_t)n + 1, f, a);
  va_end(a);
  for (char *t = v->warnings + v->nwarnings; *t; t++) if ((unsigned char)*t < ' ') *t = '?';        /* a name may have a new line, a warning is one line */
  v->nwarnings += (size_t)n;
  v->warnings[v->nwarnings++] = '\n';
  v->warnings[v->nwarnings] = 0;
  return 0;
}
