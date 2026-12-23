/* Lo stato per nome a motore fermo (ISA v4 §6): lettura, deposito, fotografia, ripristino e il file della fotografia. */
#include "interno.h"
#include "sha256.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ---- liste di posti ---- */
static int spazio(fnxrt *rt, struct lista *l, size_t altri) {
  if (l->n + altri > l->cap) {
    size_t cap = 2 * (l->n + altri);
    struct acc *x = realloc(l->x, cap * sizeof *x);
    if (!x) return fnx_memoria(rt);
    l->x = x;
    l->cap = cap;
  }
  return 0;
}

/* il posto fisico nel ciclo k */
static fnx_posto fisico(fnxrt *rt, fnx_posto p, uint64_t k) {
  uint32_t c = p.indirizzo >> 20, r = p.indirizzo & 0x3ffff;
  if (rt->s.posto) p.indirizzo = FNX_INDIRIZZO(c, FNX_SP_REG, rt->s.posto(rt->s.x, p.fpga, c, r, k) & 0x3ffff);
  return p;
}

/* np posti di registro nel ciclo k, con il valore da `parola` in poi */
int fnx_prepara(fnxrt *rt, struct lista *l, const fnx_posto *posti, uint32_t np, size_t parola, uint64_t k) {
  if (spazio(rt, l, np)) return FNXRT_EMEMORIA;
  for (uint32_t q = 0; q < np; q++) {
    fnx_posto p = fisico(rt, posti[q], k);
    l->x[l->n++] = (struct acc){p.fpga, p.indirizzo, 2 * parola + q};
  }
  return 0;
}

/* tutti i posti dove si scrive il registro r: padrone, copie, e quelli fuori dai registri che conosce solo la strada */
int fnx_prepara_registro(fnxrt *rt, struct lista *l, uint32_t r, size_t parola, uint64_t k) {
  const struct registro *x = &rt->reg[r];
  for (uint32_t c = 0; c < x->copie; c++)
    if (fnx_prepara(rt, l, rt->posti + x->posti + (size_t)c * x->np, x->np, parola, k)) return FNXRT_EMEMORIA;
  for (uint32_t q = 0; rt->s.fuori && q < x->np; q++) {
    size_t n;
    while ((n = rt->s.fuori(rt->s.x, r, q, k, rt->fuori, rt->cfuori)) > rt->cfuori) {
      fnx_posto *p = realloc(rt->fuori, 2 * n * sizeof *p);
      if (!p) return fnx_memoria(rt);
      rt->fuori = p;
      rt->cfuori = 2 * n;
    }
    if (spazio(rt, l, n)) return FNXRT_EMEMORIA;
    for (size_t i = 0; i < n; i++) l->x[l->n++] = (struct acc){rt->fuori[i].fpga, rt->fuori[i].indirizzo, 2 * parola + q};
  }
  return 0;
}

static int per_posto(const void *a, const void *b) {
  const struct acc *x = a, *y = b;
  return x->f != y->f ? (x->f < y->f ? -1 : 1) : x->a < y->a ? -1 : x->a > y->a;
}
/* da l->x[i], quanti elementi stanno in un gruppo di parole di fila; *n: quante parole. Lo stesso posto può esserci più volte */
static size_t di_fila(const struct lista *l, size_t i, uint32_t *n) {
  size_t k = i + 1;
  *n = 1;
  for (; k < l->n && l->x[k].f == l->x[i].f && l->x[k].a - l->x[k - 1].a <= 1; k++) {
    if (l->x[k].a == l->x[k - 1].a) continue;
    if (*n == NEL_GRUPPO) break;
    ++*n;
  }
  return k - i;
}

static int leggi_porta(fnxrt *rt, uint32_t f, uint32_t a, uint32_t *d, uint32_t n) {
  char testo[FNX_TESTO + 1] = "";
  int e = rt->s.leggi(rt->s.x, f, a, d, n, testo);
  return e ? fnx_strada_rotta(rt, e, "lettura dalla macchina", testo) : 0;
}
static int scrivi_porta(fnxrt *rt, uint32_t f, uint32_t a, const uint32_t *d, uint32_t n) {
  char testo[FNX_TESTO + 1] = "";
  int e = rt->s.scrivi(rt->s.x, f, a, d, n, testo);
  return e ? fnx_strada_rotta(rt, e, "scrittura nella macchina", testo) : 0;
}

/* v parte da 0. Di un registro si prende solo V: il bit 16 è il riporto (ISA §6.1) */
int fnx_leggi_lista(fnxrt *rt, struct lista *l, uint32_t *v) {
  if (l->n) qsort(l->x, l->n, sizeof *l->x, per_posto);
  for (size_t i = 0, k; i < l->n; i += k) {
    uint32_t n;
    int e;
    k = di_fila(l, i, &n);
    if ((e = leggi_porta(rt, l->x[i].f, l->x[i].a, rt->gruppo, n))) return e;
    for (size_t z = i; z < i + k; z++) v[l->x[z].v / 2] |= (rt->gruppo[l->x[z].a - l->x[i].a] & 0xffff) << 16 * (l->x[z].v % 2);
  }
  return 0;
}
/* con C = 0 (ISA §6.3). Dove lo stesso posto c'è più volte il valore è lo stesso (posti in comune di ISA §8) */
int fnx_scrivi_lista(fnxrt *rt, struct lista *l, const uint32_t *v) {
  if (l->n) qsort(l->x, l->n, sizeof *l->x, per_posto);
  for (size_t i = 0, k; i < l->n; i += k) {
    uint32_t n;
    int e;
    k = di_fila(l, i, &n);
    for (size_t z = i; z < i + k; z++) rt->gruppo[l->x[z].a - l->x[i].a] = v[l->x[z].v / 2] >> 16 * (l->x[z].v % 2) & 0xffff;
    if ((e = scrivi_porta(rt, l->x[i].f, l->x[i].a, rt->gruppo, n))) return e;
  }
  return 0;
}

int fnx_largo(fnxrt *rt, const uint32_t *v, uint32_t w, const char *nome) {
  if (!troppo_largo(v, w)) return 0;
  return fnx_strada_rotta(rt, FNXRT_EMACCHINA, nome, "la macchina dà bit accesi sopra la larghezza");
}

/* ---- memorie ---- */
/* `n` voci da `voce`, parole32(w) parole l'una. Una memoria sta in un core, quindi in una chiamata sola: W <= 32768 */
static int leggi_memoria(fnxrt *rt, const struct memoria *m, uint32_t voce, uint32_t n, uint32_t *v) {
  uint32_t p = parole32(m->w);
  int e;
  if (!n) return 0;
  memset(v, 0, 4 * (size_t)n * p);
  if ((e = leggi_porta(rt, m->f, m->a + voce * m->ppv, rt->gruppo, n * m->ppv))) return e;
  for (uint32_t z = 0; z < n; z++, v += p) {
    for (uint32_t k = 0; k < m->ppv; k++) v[k / 2] |= (rt->gruppo[z * m->ppv + k] & 0xffff) << 16 * (k % 2);
    if ((e = fnx_largo(rt, v, m->w, m->nome))) return e;
  }
  return 0;
}
static int scrivi_memoria(fnxrt *rt, const struct memoria *m, uint32_t voce, uint32_t n, const uint32_t *v) {
  if (!n) return 0;
  for (uint32_t z = 0; z < n; z++, v += parole32(m->w))
    for (uint32_t k = 0; k < m->ppv; k++) rt->gruppo[z * m->ppv + k] = v[k / 2] >> 16 * (k % 2) & 0xffff;
  return scrivi_porta(rt, m->f, m->a + voce * m->ppv, rt->gruppo, n * m->ppv);
}

/* ---- per nome ---- */
int fnxrt_leggi(fnxrt *rt, int h, uint32_t voce, uint32_t n, uint32_t *val) {
  const struct nome *x;
  const struct registro *r = NULL;
  const struct parte *p = NULL;
  const struct uscita *u = NULL;
  struct lista l = {0};
  uint32_t *v;
  int e = fnx_pronta(rt, 0);
  if (e) return e;
  if (h < 0 || h >= fnxrt_quanti(rt) || rt->nomi[h].classe == FNXRT_INGRESSO || !val)
    return fnx_errore(rt, FNXRT_EARGOMENTI, "lettura: il numero %d non è di un registro, di una memoria o di un'uscita", h);
  x = &rt->nomi[h];
  if (x->tipo == FNXRT_MEMORIA) {
    const struct memoria *m = &rt->mem[x->i];
    if (voce > m->voci || n > m->voci - voce) return fnx_errore(rt, FNXRT_EARGOMENTI, "%.300s: %u voci da %u, ma ne ha %u", m->nome, n, voce, m->voci);
    return leggi_memoria(rt, m, voce, n, val);
  }
  if (voce || n != 1) return fnx_errore(rt, FNXRT_EARGOMENTI, "%.300s: non è una memoria, serve voce = 0 e n = 1", x->nome);
  if (x->tipo == FNXRT_PORTA_OUT) {
    u = &rt->usc[x->i];
    if (!rt->j) return fnx_errore(rt, FNXRT_ESTATO, "%.300s: a ciclo 0 un'uscita non ha ancora un valore", x->nome);
  } else {
    if (x->tipo == FNXRT_PARTE) p = &rt->parti[x->i];
    r = &rt->reg[p ? p->reg : x->i];
  }
  if (!(v = calloc(parole32(u ? u->w : r->w), 4))) return fnx_memoria(rt);
  e = fnx_prepara(rt, &l, rt->posti + (u ? u->posti : r->posti), u ? u->np : r->np, 0, u ? rt->j - 1 : rt->j);
  if (!e && !(e = fnx_leggi_lista(rt, &l, v)) && !(e = fnx_largo(rt, v, u ? u->w : r->w, x->nome)))
    fnx_estrai(val, v, p ? p->bit : 0, p ? p->w : u ? u->w : r->w);
  free(v);
  free(l.x);
  return e;
}

/* le letture e le scritture del ricalcolo dei derivati, prima di toccare la macchina */
static int prepara_derivati(fnxrt *rt, struct lista *leggi, struct lista *scrivi) {
  int e = 0;
  for (size_t i = 0; i < rt->nletti && !e; i++) {
    const struct registro *r = &rt->reg[rt->letti[i]];
    e = fnx_prepara(rt, leggi, rt->posti + r->posti, r->np, r->cache, rt->j);
  }
  for (size_t i = 0; i < rt->nder && !e; i++) e = fnx_prepara_registro(rt, scrivi, rt->der[i].reg, rt->reg[rt->der[i].reg].cache, rt->j);
  return e;
}

/* il registro che un deposito tocca, o NULL se è una memoria */
static const struct registro *di_chi(const fnxrt *rt, const fnxrt_dep *d) {
  const struct nome *x = &rt->nomi[d->h];
  return x->tipo == FNXRT_REGISTRO ? &rt->reg[x->i] : x->tipo == FNXRT_PARTE ? &rt->reg[rt->parti[x->i].reg] : NULL;
}

static int controlla_deposito(fnxrt *rt, const fnxrt_dep *d, size_t i) {
  const struct nome *x;
  const struct registro *r;
  uint32_t w, voci = 1;
  if (d->h < 0 || d->h >= fnxrt_quanti(rt) || rt->nomi[d->h].classe != FNXRT_STATO)
    return fnx_errore(rt, FNXRT_EARGOMENTI, "deposito %zu: il numero %d non è di un registro o di una memoria", i, d->h);
  x = &rt->nomi[d->h];
  if ((r = di_chi(rt, d)) && r->derivato) return fnx_errore(rt, FNXRT_EARGOMENTI, "%.300s: è un registro derivato, si ricalcola da solo", x->nome);
  w = x->tipo == FNXRT_REGISTRO ? r->w : x->tipo == FNXRT_PARTE ? rt->parti[x->i].w : rt->mem[x->i].w;
  if (!r) voci = rt->mem[x->i].voci;
  if (d->voce > voci || d->n > voci - d->voce || (r && d->n != 1)) return fnx_errore(rt, FNXRT_EARGOMENTI, "%.300s: deposito di %u voci da %u, ma ne ha %u", x->nome, d->n, d->voce, voci);
  if (d->n && !d->val) return fnx_errore(rt, FNXRT_EARGOMENTI, "%.300s: deposito senza valori", x->nome);
  for (uint32_t z = 0; z < d->n; z++)
    if (troppo_largo(d->val + (size_t)z * parole32(w), w)) return fnx_errore(rt, FNXRT_EARGOMENTI, "%.300s: bit accesi sopra la larghezza %u", x->nome, w);
  return 0;
}

int fnxrt_deposita(fnxrt *rt, const fnxrt_dep *d, size_t n) {
  struct lista prima = {0}, scrivi = {0}, dl = {0}, ds = {0};
  struct tocco { uint32_t r; int letto; size_t off; } *t = NULL;
  size_t nt = 0, parole = 0;
  uint32_t *v = NULL;
  int e = fnx_pronta(rt, 0);
  if (e) return e;
  if (n && !d) return fnx_errore(rt, FNXRT_EARGOMENTI, "deposito: manca la lista");
  for (size_t i = 0; i < n; i++)
    if ((e = controlla_deposito(rt, &d[i], i))) return e;
  if (!n) return FNXRT_OK;
  /* i registri toccati, una volta l'uno; si rilegge prima solo chi comincia da una sua parte */
  if (!(t = malloc(n * sizeof *t))) return fnx_memoria(rt);
  for (size_t i = 0; i < n; i++) {
    const struct registro *r = di_chi(rt, &d[i]);
    if (!r || rt->toccato[r - rt->reg]) continue;
    t[nt] = (struct tocco){(uint32_t)(r - rt->reg), rt->nomi[d[i].h].tipo == FNXRT_PARTE, parole};
    rt->toccato[r - rt->reg] = 1;
    parole += parole32(r->w);
    nt++;
  }
  for (size_t i = 0; i < nt && !e; i++) {
    const struct registro *r = &rt->reg[t[i].r];
    if (t[i].letto) e = fnx_prepara(rt, &prima, rt->posti + r->posti, r->np, t[i].off, rt->j);
    if (!e) e = fnx_prepara_registro(rt, &scrivi, t[i].r, t[i].off, rt->j);
  }
  if (!e && !(v = calloc(parole + 1, 4))) e = fnx_memoria(rt);
  if (!e) e = prepara_derivati(rt, &dl, &ds);
  /* da qui si tocca la macchina */
  if (!e) e = fnx_leggi_lista(rt, &prima, v);
  for (size_t i = 0; i < nt; i++) {
    const struct registro *r = &rt->reg[t[i].r];
    if (!e && t[i].letto) e = fnx_largo(rt, v + t[i].off, r->w, r->nome);
    rt->toccato[t[i].r] = (uint32_t)i;          /* da "toccato" a "dove sta in t" */
  }
  for (size_t i = 0; i < n && !e; i++) {        /* nell'ordine del gruppo: ognuno vede quelli prima */
    const struct nome *x = &rt->nomi[d[i].h];
    const struct registro *r = di_chi(rt, &d[i]);
    if (!r) e = scrivi_memoria(rt, &rt->mem[x->i], d[i].voce, d[i].n, d[i].val);
    else {
      const struct parte *p = x->tipo == FNXRT_PARTE ? &rt->parti[x->i] : NULL;
      fnx_metti(v + t[rt->toccato[r - rt->reg]].off, d[i].val, p ? p->bit : 0, p ? p->w : r->w);
    }
  }
  for (size_t i = 0; i < nt; i++) rt->toccato[t[i].r] = 0;
  if (!e) e = fnx_scrivi_lista(rt, &scrivi, v);
  if (!e) e = fnx_ricalcola(rt, &dl, &ds);
  free(t); free(v); free(prima.x); free(scrivi.x); free(dl.x); free(ds.x);
  return e;
}

/* ---- fotografia ---- */
static fnxrt_foto *foto_nuova(const fnxrt *rt, size_t ncoda) {
  size_t m = rt->nstato + ncoda * rt->nbing;
  fnxrt_foto *f = m > (SIZE_MAX / 2 - sizeof *f) / 4 ? NULL : calloc(1, sizeof *f + 4 * m);
  if (!f) return NULL;
  memcpy(f->impronta, rt->impronta, 32);
  f->nstato = rt->nstato;
  f->ncoda = ncoda;
  f->ngruppo = rt->nbing;
  return f;
}

int fnxrt_fotografa(fnxrt *rt, fnxrt_foto **out) {
  struct lista l = {0};
  fnxrt_foto *f;
  int e = fnx_pronta(rt, 0);
  if (e) return e;
  if (!out) return fnx_errore(rt, FNXRT_EARGOMENTI, "fotografia: manca dove metterla");
  *out = NULL;
  if (!(f = foto_nuova(rt, rt->coda.n))) return fnx_memoria(rt);
  f->j = rt->j;
  f->errore = rt->coda.errore == FNXRT_EBANCO;  /* con la memoria finita il banco non è stato chiamato: k si richiede (§3 del progetto) */
  if (rt->coda.n) memcpy(f->v + f->nstato, rt->coda.v + rt->coda.primo * rt->nbing, 4 * rt->coda.n * rt->nbing);
  for (uint32_t i = 0; i < rt->nreg && !e; i++) e = fnx_prepara(rt, &l, rt->posti + rt->reg[i].posti, rt->reg[i].np, rt->reg[i].off, rt->j);
  for (uint32_t i = 0; rt->j && i < rt->nusc && !e; i++) e = fnx_prepara(rt, &l, rt->posti + rt->usc[i].posti, rt->usc[i].np, rt->usc[i].off, rt->j - 1);
  if (!e) e = fnx_leggi_lista(rt, &l, f->v);
  for (uint32_t i = 0; i < rt->nreg && !e; i++) e = fnx_largo(rt, f->v + rt->reg[i].off, rt->reg[i].w, rt->reg[i].nome);
  for (uint32_t i = 0; i < rt->nusc && !e; i++) e = fnx_largo(rt, f->v + rt->usc[i].off, rt->usc[i].w, rt->usc[i].nome);
  for (uint32_t i = 0; i < rt->nmem && !e; i++) e = leggi_memoria(rt, &rt->mem[i], 0, rt->mem[i].voci, f->v + rt->mem[i].off);
  free(l.x);
  if (e) free(f);
  else *out = f;
  return e;
}

/* ISA §6.4, nell'ordine: il ciclo, i registri (derivati compresi), le uscite del ciclo prima, le memorie. Il programma non si
 * ricarica: costanti e istruzioni non le scrive nessuno (ISA §2.5) */
int fnxrt_ripristina(fnxrt *rt, const fnxrt_foto *f) {
  char testo[FNX_TESTO + 1] = "";
  struct lista l = {0};
  uint32_t *coda = NULL;
  size_t nc;
  int e = fnx_pronta(rt, 1);
  if (e) return e;
  if (!f) return fnx_errore(rt, FNXRT_EARGOMENTI, "ripristino: manca la fotografia");
  if (memcmp(f->impronta, rt->impronta, 32)) return fnx_errore(rt, FNXRT_EARGOMENTI, "ripristino: la fotografia è di un altro programma");
  nc = f->ncoda * f->ngruppo;
  for (uint32_t i = 0; i < rt->nreg && !e; i++) e = fnx_prepara_registro(rt, &l, i, rt->reg[i].off, f->j);
  for (uint32_t i = 0; f->j && i < rt->nusc && !e; i++) e = fnx_prepara(rt, &l, rt->posti + rt->usc[i].posti, rt->usc[i].np, rt->usc[i].off, f->j - 1);
  if (!e && !(coda = malloc(4 * nc + 4))) e = fnx_memoria(rt);
  if (e) {
    free(l.x);
    return e;
  }
  if ((e = rt->s.scrivi_ciclo(rt->s.x, f->j, testo))) e = fnx_strada_rotta(rt, e, "scrittura del numero del ciclo", testo);
  if (!e) e = fnx_scrivi_lista(rt, &l, f->v);
  for (uint32_t i = 0; i < rt->nmem && !e; i++) e = scrivi_memoria(rt, &rt->mem[i], 0, rt->mem[i].voci, f->v + rt->mem[i].off);
  free(l.x);
  if (e) {
    free(coda);
    return e;
  }
  memcpy(coda, f->v + f->nstato, 4 * nc);
  free(rt->coda.v);
  rt->coda = (struct coda){coda, 0, f->ncoda, f->ncoda, f->errore ? FNXRT_EBANCO : 0, "l'errore era nella fotografia"};
  rt->j = f->j;
  for (uint32_t i = 0; i < rt->ning; i++) rt->ing[i].dato = 0;
  rt->cond = BUONA;
  return FNXRT_OK;
}

uint64_t fnxrt_foto_ciclo(const fnxrt_foto *f) { return f->j; }
void fnxrt_foto_libera(fnxrt_foto *f) { free(f); }

/* Il file, prima il byte più basso: "FNXFOTO1", impronta (32), ciclo (8), gruppi in coda (8), errore in coda (4), parole di stato e
 * gruppi (4 l'una), sha256 di tutto quello che c'è prima. */
#define TESTA 60
static void metti(uint8_t *p, uint64_t v, int n) {
  for (int i = 0; i < n; i++) p[i] = (uint8_t)(v >> 8 * i);
}
static uint64_t prendi(const uint8_t *p, int n) {
  uint64_t v = 0;
  while (n--) v = v << 8 | p[n];
  return v;
}

static int scrivi_foto(FILE *o, const fnxrt_foto *f) {
  struct sha256 h;
  uint8_t t[4096], fine[32];
  size_t m = f->nstato + f->ncoda * f->ngruppo, k = TESTA;
  memcpy(t, "FNXFOTO1", 8);
  memcpy(t + 8, f->impronta, 32);
  metti(t + 40, f->j, 8);
  metti(t + 48, f->ncoda, 8);
  metti(t + 56, (uint64_t)f->errore, 4);
  fnx_sha256_inizia(&h);
  for (size_t i = 0; i <= m; i++) {
    if (i == m || k + 4 > sizeof t) {
      fnx_sha256_aggiungi(&h, t, k);
      if (fwrite(t, 1, k, o) != k) return 0;
      k = 0;
    }
    if (i < m) metti(t + k, f->v[i], 4);
    k += 4;
  }
  fnx_sha256_finisci(&h, fine);
  return fwrite(fine, 1, 32, o) == 32;
}

int fnxrt_foto_salva(fnxrt *rt, const fnxrt_foto *f, const char *file) {
  char *nome;
  FILE *o;
  int bene;
  if (rt->dentro) return fnx_pronta(rt, 0);
  if (!f || !file) return fnx_errore(rt, FNXRT_EARGOMENTI, "fotografia su file: manca la fotografia o il nome");
  if (!(nome = malloc(strlen(file) + 5))) return fnx_memoria(rt);
  strcat(strcpy(nome, file), ".tmp");           /* e poi si rinomina: una fotografia buona non si rovina a metà */
  if ((bene = (o = fopen(nome, "wb")) != NULL)) {
    bene = scrivi_foto(o, f);
    bene = !fclose(o) && bene && !rename(nome, file);
    if (!bene) remove(nome);
  }
  free(nome);
  return bene ? FNXRT_OK : fnx_errore(rt, FNXRT_EFILE, "%.400s: non si scrive", file);
}

/* ogni valore sta nella sua larghezza? Lo sha256 non lo dice, se il file l'ha scritto un altro programma */
static int foto_sana(const fnxrt *rt, const fnxrt_foto *f) {
  for (uint32_t i = 0; i < rt->nreg; i++)
    if (troppo_largo(f->v + rt->reg[i].off, rt->reg[i].w)) return 0;
  for (uint32_t i = 0; i < rt->nusc; i++)
    if (troppo_largo(f->v + rt->usc[i].off, rt->usc[i].w)) return 0;
  for (uint32_t i = 0; i < rt->nmem; i++)
    for (uint32_t z = 0; z < rt->mem[i].voci; z++)
      if (troppo_largo(f->v + rt->mem[i].off + (size_t)z * parole32(rt->mem[i].w), rt->mem[i].w)) return 0;
  for (size_t g = 0; rt->nbing && g < f->ncoda; g++)      /* senza parole il numero viene dal file: non lo limita niente */
    for (uint32_t i = 0; i < rt->ning; i++)
      if (troppo_largo(f->v + f->nstato + g * f->ngruppo + rt->ing[i].banco, rt->ing[i].w)) return 0;
  return 1;
}

int fnxrt_foto_leggi(fnxrt *rt, const char *file, fnxrt_foto **out) {
  struct sha256 h;
  uint8_t t[4096], fine[32], *p;
  FILE *i = NULL;
  long lungo = 0;
  uint64_t nc = 0;
  size_t m = 0;
  fnxrt_foto *f = NULL;
  int e = 0;
  if (rt->dentro || rt->cond == ROTTA) return fnx_pronta(rt, 0);
  if (!out || !file) return fnx_errore(rt, FNXRT_EARGOMENTI, "fotografia da file: manca il nome o dove metterla");
  *out = NULL;
  if (!(i = fopen(file, "rb")) || fseek(i, 0, SEEK_END) || (lungo = ftell(i)) < 0 || fseek(i, 0, SEEK_SET))
    e = fnx_errore(rt, FNXRT_EFILE, "%.400s: non si legge", file);
  else if (lungo < TESTA + 32 || fread(t, 1, TESTA, i) != TESTA || memcmp(t, "FNXFOTO1", 8))
    e = fnx_errore(rt, FNXRT_EFILE, "%.400s: non è una fotografia", file);
  else if (memcmp(t + 8, rt->impronta, 32)) e = fnx_errore(rt, FNXRT_EFILE, "%.400s: la fotografia è di un altro programma", file);
  else {
    size_t parole = ((size_t)lungo - TESTA - 32) / 4;
    nc = prendi(t + 48, 8);
    /* i gruppi di un programma senza ingressi non hanno parole: lì il numero lo garantisce solo lo sha256 */
    if (((size_t)lungo - TESTA) % 4 || parole < rt->nstato || (rt->nbing ? nc != (parole - rt->nstato) / rt->nbing || (parole - rt->nstato) % rt->nbing : parole != rt->nstato))
      e = fnx_errore(rt, FNXRT_EFILE, "%.400s: lunghezza sbagliata", file);
    else if (!(f = foto_nuova(rt, (size_t)nc))) e = fnx_memoria(rt);
  }
  if (!e) {
    f->j = prendi(t + 40, 8);
    f->errore = prendi(t + 56, 4) != 0;
    m = f->nstato + f->ncoda * f->ngruppo;
    p = (uint8_t *)f->v;                        /* si legge sul posto, poi si gira se serve */
    fnx_sha256_inizia(&h);
    fnx_sha256_aggiungi(&h, t, TESTA);
    if (fread(p, 1, 4 * m, i) != 4 * m || fread(t, 1, 32, i) != 32) e = fnx_errore(rt, FNXRT_EFILE, "%.400s: non si legge fino in fondo", file);
    else {
      fnx_sha256_aggiungi(&h, p, 4 * m);
      fnx_sha256_finisci(&h, fine);
      if (memcmp(t, fine, 32)) e = fnx_errore(rt, FNXRT_EFILE, "%.400s: fotografia rovinata", file);
      for (size_t k = 0; k < m; k++) f->v[k] = (uint32_t)prendi(p + 4 * k, 4);
      if (!e && !foto_sana(rt, f)) e = fnx_errore(rt, FNXRT_EFILE, "%.400s: ha bit accesi sopra una larghezza", file);
    }
  }
  if (i) fclose(i);
  if (e) free(f);
  else *out = f;
  return e;
}
