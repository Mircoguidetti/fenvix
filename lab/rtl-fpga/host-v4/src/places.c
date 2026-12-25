/* Where things are (ISA v4 §2.3, §6.2, §6.3): registers with two copies, the mailboxes that hold the state of other FPGAs, and which
 * outputs arrive during a run. */
#include <stdlib.h>
#include "internal.h"

static int by_word(const void *a, const void *b) {
  const struct mail_of *x = a, *y = b;
  return x->reg != y->reg ? (x->reg < y->reg ? -1 : 1) : x->word < y->word ? -1 : x->word > y->word;
}
int v4_places(fnx_v4 *v) {
  const struct program *p = &v->p;
  size_t n = 0;
  for (uint32_t i = 0; i < p->nb; i++)
    for (uint32_t e = 0; p->b[i].type == T_STATE && e < p->b[i].n; e++) n += p->b[i].e[e].nm;
  if (!(v->mail = v4_new(v, &v->pool, n, sizeof *v->mail))) return FNXRT_EMEMORY;
  for (uint32_t i = 0; i < p->nb; i++)
    for (uint32_t e = 0; p->b[i].type == T_STATE && e < p->b[i].n; e++) {
      const struct entry *x = &p->b[i].e[e];
      for (uint32_t m = 0; m < x->nm; m++) v->mail[v->nmail++] = (struct mail_of){x->name, x->word, p->b[i].to, x->m[m].core, x->m[m].place};
    }
  if (n) qsort(v->mail, n, sizeof *v->mail, by_word);
  return 0;
}

uint32_t v4_place(void *x, uint32_t fpga, uint32_t core, uint32_t r, uint64_t k) {
  const struct program *p = &((fnx_v4 *)x)->p;
  return v4_double(p, &p->core[fpga * p->cores + core], r) ? r ^ (uint32_t)(k & 1) : r;
}

size_t v4_outside(void *x, uint32_t reg, uint32_t q, uint64_t k, fnx_place *out, size_t max) {
  const fnx_v4 *v = x;
  const struct mail_of key = {.reg = reg, .word = q};
  size_t low = 0, high = v->nmail, n = 0;
  while (low < high) {                          /* the first one of this word */
    size_t mid = low + (high - low) / 2;
    if (by_word(&v->mail[mid], &key) < 0) low = mid + 1; else high = mid;
  }
  for (; low < v->nmail && !by_word(&v->mail[low], &key); low++, n++)
    if (n < max) out[n] = (fnx_place){v->mail[low].fpga, V4_CORE(v->mail[low].core, V4_SP_CTL, V4_CTL_MAILBOX + 2 * v->mail[low].place + (k & 1))};
  return n;
}

int v4_arrives(void *x, uint32_t output) { return ((fnx_v4 *)x)->p.arrives[output]; }
