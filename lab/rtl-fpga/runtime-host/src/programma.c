/* I due file del programma (ISA v4 §8), la mappa dei nomi e i suoi controlli. Quello che sta nelle tabelle del core (istruzioni,
 * cassette, lotti, costanti) lo controlla la strada: qui si guarda solo se i nomi e i posti stanno insieme. */
#include "interno.h"
#include "sha256.h"
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define LARGHEZZA_MASSIMA (1u << 24)
#define LARGHEZZA_NODO (1u << 16)       /* nei coni: una divisione costa il quadrato della larghezza, qui un quarto di secondo */

int fnx_errore(fnxrt *rt, int codice, const char *f, ...) {
  va_list a;
  va_start(a, f);
  vsnprintf(rt->testo, sizeof rt->testo, f, a);
  va_end(a);
  return rt->codice = codice;
}
int fnx_memoria(fnxrt *rt) { return fnx_errore(rt, FNXRT_EMEMORIA, "memoria dell'host finita"); }

int fnx_pronta(fnxrt *rt, int pure_da_rimettere) {
  if (rt->dentro) return fnx_errore(rt, FNXRT_ESTATO, "chiamata da dentro una corsa: il banco può usare solo i nomi");
  if (rt->cond == BUONA || (pure_da_rimettere && rt->cond == DA_RIMETTERE)) return 0;
  return fnx_errore(rt, FNXRT_ESTATO, rt->cond == DA_RIMETTERE ? "dopo un errore del banco serve fnxrt_carica o fnxrt_ripristina"
                                      : rt->cond == DA_CARICARE ? "prima serve fnxrt_carica" : "il programma non è stato aperto");
}

int fnx_strada_rotta(fnxrt *rt, int codice, const char *dove, const char *testo) {
  if (rt->cond != ROTTA) rt->cond = DA_CARICARE;
  if (!(rt->cond == ROTTA && codice == FNXRT_EPROGRAMMA) && codice != FNXRT_ENONADATTO && codice != FNXRT_ETEMPO && codice != FNXRT_EMACCHINA &&
      codice != FNXRT_EMEMORIA) codice = FNXRT_ESTRADA;
  return fnx_errore(rt, codice, "%s: %s", dove, testo[0] ? testo : "errore senza testo");
}

/* ---- lettura del documento ---- */
/* le funzioni qui sotto tornano 0, oppure -1 con l'errore già scritto */
#define D (&rt->doc)
#define X(i) (D->x[i])
#define CHIAVE(i) (D->t + X(i).chiave)
#define VIOLA(...) (fnx_errore(rt, FNXRT_EPROGRAMMA, __VA_ARGS__), -1)

static int intero(fnxrt *rt, uint32_t i, const char *che, int64_t min, int64_t max, uint32_t *v) {
  if (!i) return VIOLA("%s: manca", che);
  if (X(i).tipo != J_INTERO) return VIOLA("%s: serve un intero", che);
  if (X(i).v.i < min || X(i).v.i > max) return VIOLA("%s: %lld fuori da %lld-%lld", che, (long long)X(i).v.i, (long long)min, (long long)max);
  *v = (uint32_t)X(i).v.i;
  return 0;
}
static int campo(fnxrt *rt, uint32_t o, const char *nome, const char *k, int64_t min, int64_t max, uint32_t *v) {
  char che[400];
  snprintf(che, sizeof che, "%.300s, %s", nome, k);
  return intero(rt, fnx_json_cerca(D, o, k), che, min, max, v);
}
static int cerca_tipo(fnxrt *rt, uint32_t o, const char *nome, const char *k, int tipo, uint32_t *i) {
  *i = fnx_json_cerca(D, o, k);
  if (!*i || X(*i).tipo != tipo) return VIOLA("%.300s: %s %s", nome, k, *i ? "non ha la forma giusta" : "manca");
  return 0;
}
static int testo(fnxrt *rt, uint32_t i, const char *che, const char **s) {
  if (!i || X(i).tipo != J_TESTO) return VIOLA("%.300s: serve un nome", che);
  *s = D->t + X(i).v.testo;
  return 0;
}

/* ---- nomi ---- */
static size_t impasta(int classe, const char *s) {
  uint64_t h = 1469598103934665603u + (uint64_t)classe;
  for (; *s; s++) h = (h ^ (unsigned char)*s) * 1099511628211u;
  return (size_t)(h ^ h >> 29);
}
static int trova(const fnxrt *rt, int classe, const char *s) {
  if (!rt->mtab) return -1;
  for (size_t h = impasta(classe, s) & (rt->mtab - 1); rt->tab[h]; h = (h + 1) & (rt->mtab - 1)) {
    const struct nome *x = &rt->nomi[rt->tab[h] - 1];
    if (x->classe == classe && !strcmp(x->nome, s)) return (int)rt->tab[h] - 1;
  }
  return -1;
}
static int aggiungi(fnxrt *rt, int classe, int tipo, const char *s, uint32_t i) {
  size_t h;
  if (trova(rt, classe, s) >= 0) return VIOLA("due nomi uguali: %.300s", s);
  rt->nomi[rt->nnomi] = (struct nome){s, classe, tipo, i};
  for (h = impasta(classe, s) & (rt->mtab - 1); rt->tab[h];) h = (h + 1) & (rt->mtab - 1);
  rt->tab[h] = ++rt->nnomi;
  return 0;
}

/* ---- posti ---- */
/* posti già presi dallo stato: insieme con indirizzamento aperto. La chiave non è mai 0 */
struct insieme { uint64_t *x; size_t m; };
static uint64_t chiave(fnx_posto p) { return ((uint64_t)p.fpga << 32 | p.indirizzo) + 1; }
static int dentro(struct insieme *s, fnx_posto p, int metti) {
  uint64_t k = chiave(p);
  size_t h = (size_t)(k * 0x9e3779b97f4a7c15u >> 20) & (s->m - 1);
  for (; s->x[h]; h = (h + 1) & (s->m - 1))
    if (s->x[h] == k) return 1;
  if (metti) s->x[h] = k;
  return 0;
}

struct mappa {                  /* quello che serve solo durante l'apertura */
  uint32_t F, core, R, W;
  uint8_t *ce;                  /* ce[f * core + c]: il core c'è */
  struct insieme stato;
};

/* [FPGA, core, registro] */
static int leggi_posto(fnxrt *rt, const struct mappa *m, uint32_t i, const char *nome, fnx_posto *p) {
  uint32_t v[3], k = fnx_json_figlio(D, i);
  if (X(i).tipo != J_LISTA || X(i).n != 3) return VIOLA("%.300s: un posto è [FPGA, core, registro]", nome);
  for (int z = 0; z < 3; z++, k = X(k).segue)
    if (intero(rt, k, nome, 0, (int64_t)(z == 0 ? m->F : z == 1 ? m->core : m->R) - 1, &v[z])) return -1;
  if (!m->ce[v[0] * m->core + v[1]]) return VIOLA("%.300s: il core %u della FPGA %u non c'è", nome, v[1], v[0]);
  *p = (fnx_posto){v[0], FNX_INDIRIZZO(v[1], FNX_SP_REG, v[2])};
  return 0;
}
/* np posti in rt->posti */
static int leggi_posti(fnxrt *rt, const struct mappa *m, uint32_t i, const char *nome, uint32_t np) {
  uint32_t k = fnx_json_figlio(D, i);
  if (X(i).tipo != J_LISTA || X(i).n != np) return VIOLA("%.300s: servono %u posti", nome, np);
  for (; k; k = X(k).segue)
    if (leggi_posto(rt, m, k, nome, &rt->posti[rt->nposti++])) return -1;
  return 0;
}

static int registri(fnxrt *rt, struct mappa *m, uint32_t o) {
  for (uint32_t k = fnx_json_figlio(D, o); k; k = X(k).segue) {
    struct registro *r = &rt->reg[rt->nreg];
    uint32_t pad, cop, c;
    r->nome = CHIAVE(k);
    r->cache = SIZE_MAX;
    r->posti = rt->nposti;
    r->off = rt->nstato;
    if (campo(rt, k, r->nome, "w", 1, LARGHEZZA_MASSIMA, &r->w) || cerca_tipo(rt, k, r->nome, "padrone", J_LISTA, &pad) ||
        cerca_tipo(rt, k, r->nome, "copie", J_LISTA, &cop)) return -1;
    r->np = parole16(r->w);
    r->copie = 1 + X(cop).n;
    if (leggi_posti(rt, m, pad, r->nome, r->np)) return -1;
    for (c = fnx_json_figlio(D, cop); c; c = X(c).segue)
      if (leggi_posti(rt, m, c, r->nome, r->np)) return -1;
    for (size_t i = 0; i < (size_t)r->copie * r->np; i++) {
      const fnx_posto *p = &rt->posti[r->posti + i], *q = &rt->posti[r->posti + i % r->np];
      if (i >= r->np && p->fpga == q->fpga && p->indirizzo == q->indirizzo) continue;   /* la copia usa la parola del padrone (§8) */
      if (dentro(&m->stato, *p, 1))
        return VIOLA("%.300s: il posto [%u, %u, %u] è già di un registro", r->nome, p->fpga, p->indirizzo >> 20, p->indirizzo & 0x3ffff);
    }
    if (aggiungi(rt, FNXRT_STATO, FNXRT_REGISTRO, r->nome, rt->nreg)) return -1;
    rt->nstato += parole32(r->w);
    rt->nreg++;
  }
  return 0;
}

static int per_registro_e_bit(const void *a, const void *b) {
  const struct parte *x = a, *y = b;
  return x->reg != y->reg ? (x->reg < y->reg ? -1 : 1) : x->bit < y->bit ? -1 : x->bit > y->bit;
}
static int parti(fnxrt *rt, uint32_t o) {
  if (!o) return 0;
  for (uint32_t k = fnx_json_figlio(D, o); k; k = X(k).segue) {
    struct parte *p = &rt->parti[rt->nparti++];
    const char *s;
    int h;
    p->nome = CHIAVE(k);
    if (testo(rt, fnx_json_cerca(D, k, "registro"), p->nome, &s)) return -1;
    if ((h = trova(rt, FNXRT_STATO, s)) < 0) return VIOLA("%.300s: sta in %.300s, che non è un registro", p->nome, s);
    p->reg = rt->nomi[h].i;
    if (campo(rt, k, p->nome, "bit", 0, (int64_t)rt->reg[p->reg].w - 1, &p->bit) ||
        campo(rt, k, p->nome, "w", 1, (int64_t)rt->reg[p->reg].w - p->bit, &p->w)) return -1;
  }
  if (rt->nparti) qsort(rt->parti, rt->nparti, sizeof *rt->parti, per_registro_e_bit);
  for (uint32_t i = 1; i < rt->nparti; i++) {
    const struct parte *p = &rt->parti[i], *q = p - 1;
    if (q->reg == p->reg && q->bit + q->w > p->bit) return VIOLA("%.300s e %.300s si sovrappongono", q->nome, p->nome);
  }
  for (uint32_t i = 0; i < rt->nparti; i++)     /* dopo: finché si leggono, i nomi di stato sono solo registri */
    if (aggiungi(rt, FNXRT_STATO, FNXRT_PARTE, rt->parti[i].nome, i)) return -1;
  return 0;
}

static int uscite(fnxrt *rt, struct mappa *m, uint32_t o) {
  for (uint32_t k = fnx_json_figlio(D, o); k; k = X(k).segue) {
    struct uscita *u = &rt->usc[rt->nusc];
    uint32_t p;
    u->nome = CHIAVE(k);
    u->posti = rt->nposti;
    u->off = rt->nstato;
    if (campo(rt, k, u->nome, "w", 1, LARGHEZZA_MASSIMA, &u->w) || cerca_tipo(rt, k, u->nome, "parole", J_LISTA, &p)) return -1;
    u->np = parole16(u->w);
    if (leggi_posti(rt, m, p, u->nome, u->np)) return -1;
    for (uint32_t i = 0; i < u->np; i++)
      if (dentro(&m->stato, rt->posti[u->posti + i], 0)) return VIOLA("uscita %.300s: un suo posto è di un registro", u->nome);
    if (aggiungi(rt, FNXRT_USCITA, FNXRT_PORTA_OUT, u->nome, rt->nusc)) return -1;
    rt->nstato += parole32(u->w);
    rt->nusc++;
  }
  return 0;
}

static int ingressi(fnxrt *rt, uint32_t o) {
  for (uint32_t k = fnx_json_figlio(D, o); k; k = X(k).segue) {
    struct ingresso *x = &rt->ing[rt->ning];
    x->nome = CHIAVE(k);
    x->banco = rt->nbing;
    if (campo(rt, k, x->nome, "w", 1, LARGHEZZA_MASSIMA, &x->w) || aggiungi(rt, FNXRT_INGRESSO, FNXRT_PORTA_IN, x->nome, rt->ning)) return -1;
    rt->nbing += parole32(x->w);
    rt->ning++;
  }
  return 0;
}

static int per_posto(const void *a, const void *b) {
  const struct memoria *x = *(const struct memoria *const *)a, *y = *(const struct memoria *const *)b;
  uint64_t p = (uint64_t)x->f << 32 | x->a, q = (uint64_t)y->f << 32 | y->a;
  return p < q ? -1 : p > q;
}
static int memorie(fnxrt *rt, const struct mappa *m, uint32_t o) {
  const struct memoria **per;
  int e = 0;
  for (uint32_t k = fnx_json_figlio(D, o); k; k = X(k).segue) {
    struct memoria *x = &rt->mem[rt->nmem];
    uint32_t core, base;
    x->nome = CHIAVE(k);
    x->off = rt->nstato;
    if (campo(rt, k, x->nome, "fpga", 0, (int64_t)m->F - 1, &x->f) || campo(rt, k, x->nome, "core", 0, (int64_t)m->core - 1, &core) ||
        campo(rt, k, x->nome, "base", 0, (int64_t)m->W - 1, &base) || campo(rt, k, x->nome, "w", 1, 16 * (int64_t)m->W, &x->w) ||
        campo(rt, k, x->nome, "parole_per_voce", 1, m->W, &x->ppv) || campo(rt, k, x->nome, "profondita", 1, m->W, &x->voci)) return -1;
    if (!m->ce[x->f * m->core + core]) return VIOLA("memoria %.300s: il core %u della FPGA %u non c'è", x->nome, core, x->f);
    if (x->ppv != parole16(x->w)) return VIOLA("memoria %.300s: %u parole per voce, ma %u bit ne vogliono %u", x->nome, x->ppv, x->w, parole16(x->w));
    if ((uint64_t)base + (uint64_t)x->ppv * x->voci > m->W) return VIOLA("memoria %.300s: esce dalla memoria del core", x->nome);
    x->a = FNX_INDIRIZZO(core, FNX_SP_MEM, base);
    if (aggiungi(rt, FNXRT_STATO, FNXRT_MEMORIA, x->nome, rt->nmem)) return -1;
    rt->nstato += (size_t)parole32(x->w) * x->voci;
    rt->nmem++;
  }
  if (rt->nmem < 2) return 0;
  if (!(per = malloc(rt->nmem * sizeof *per))) return fnx_memoria(rt), -1;
  for (uint32_t i = 0; i < rt->nmem; i++) per[i] = &rt->mem[i];
  qsort(per, rt->nmem, sizeof *per, per_posto);
  for (uint32_t i = 1; i < rt->nmem && !e; i++)
    if (per[i - 1]->f == per[i]->f && per[i - 1]->a + per[i - 1]->ppv * per[i - 1]->voci > per[i]->a)
      e = VIOLA("le memorie %.300s e %.300s si sovrappongono", per[i - 1]->nome, per[i]->nome);
  free(per);
  return e;
}

static int condizioni(fnxrt *rt, uint32_t o) {
  if (!o) return 0;
  if (X(o).tipo != J_LISTA || X(o).n > 16) return VIOLA("condizioni: serve una lista di 16 nomi al più");
  for (uint32_t k = fnx_json_figlio(D, o); k; k = X(k).segue) {
    if (testo(rt, k, "condizioni", &rt->cnd[rt->ncnd])) return -1;
    for (int i = 0; i < rt->ncnd; i++)
      if (!strcmp(rt->cnd[i], rt->cnd[rt->ncnd])) return VIOLA("condizione %.300s ripetuta", rt->cnd[i]);
    rt->ncnd++;
  }
  return 0;
}

/* ---- derivati ---- */
struct coni { size_t nnodi, nargs, nprendi, ncost, ccost, off; uint32_t w; };      /* quanto è già usato; w: il nodo più largo */

/* fa posto per altre n parole, a 0, in fondo a rt->costanti: chi le usa tiene il posto, non il puntatore */
static int posto_costanti(fnxrt *rt, struct coni *c, size_t n) {
  if (c->ncost + n > c->ccost) {
    size_t cap = 2 * (c->ncost + n);
    uint32_t *v = realloc(rt->costanti, 4 * cap);
    if (!v) return fnx_memoria(rt), -1;
    rt->costanti = v;
    c->ccost = cap;
  }
  memset(rt->costanti + c->ncost, 0, 4 * n);
  return 0;
}
/* un intero >= 0 di qualunque lunghezza; g->w sono i suoi bit, almeno 1 */
static int costante(fnxrt *rt, struct coni *c, uint32_t i, const char *nome, struct arg *g) {
  uint32_t *v, n = 1;
  if (!i || (X(i).tipo != J_INTERO && X(i).tipo != J_GRANDE)) return VIOLA("derivato %.300s: serve un intero", nome);
  if (X(i).tipo == J_INTERO ? X(i).v.i < 0 : D->t[X(i).v.testo] == '-') return VIOLA("derivato %.300s: costante negativa", nome);
  if (posto_costanti(rt, c, X(i).tipo == J_INTERO ? 2 : X(i).n / 9 + 2)) return -1;
  v = rt->costanti + c->ncost;
  if (X(i).tipo == J_INTERO) {
    v[0] = (uint32_t)X(i).v.i;
    if ((v[1] = (uint32_t)(X(i).v.i >> 32))) n = 2;
  } else {
    const char *t = D->t + X(i).v.testo, *fine = t + X(i).n;
    while (t < fine) {                          /* nove cifre alla volta */
      uint32_t dieci = 1;
      uint64_t r = 0;
      for (int k = 0; k < 9 && t < fine; k++, dieci *= 10) r = 10 * r + (uint64_t)(*t++ - '0');
      for (uint32_t q = 0; q < n; q++) {
        r += (uint64_t)v[q] * dieci;
        v[q] = (uint32_t)r;
        r >>= 32;
      }
      if (r) v[n++] = (uint32_t)r;
    }
  }
  *g = (struct arg){1, c->ncost, 32 * n};
  while (g->w > 1 && !(v[(g->w - 1) / 32] >> (g->w - 1) % 32 & 1)) g->w--;
  c->ncost += n;
  return 0;
}
/* la costante g, larga w bit: una copia con gli zeri sopra */
static int allarga(fnxrt *rt, struct coni *c, struct arg *g, uint32_t w, const char *nome) {
  if (g->w > w) return VIOLA("derivato %.300s: una costante da %u bit dove ne servono %u", nome, g->w, w);
  if (posto_costanti(rt, c, parole32(w))) return -1;
  memcpy(rt->costanti + c->ncost, rt->costanti + g->off, 4 * (size_t)parole32(g->w));
  *g = (struct arg){1, c->ncost, w};
  c->ncost += parole32(w);
  return 0;
}

/* un argomento: ["r", nome], ["k", costante], ["n", indice]. *k = 1 se è una costante, che non ha larghezza */
static int argomento(fnxrt *rt, struct coni *c, const struct derivato *x, uint32_t quanti, uint32_t i, struct arg *g, int *k) {
  const char *nome = rt->reg[x->reg].nome, *t, *s;
  uint32_t a, b, n;
  *k = 0;
  if (!i || X(i).tipo != J_LISTA || X(i).n != 2) return VIOLA("derivato %.300s: argomento che non è una coppia", nome);
  a = fnx_json_figlio(D, i);
  b = X(a).segue;
  if (testo(rt, a, nome, &t)) return -1;
  if (!strcmp(t, "k")) {
    *k = 1;
    return costante(rt, c, b, nome, g);
  }
  if (!strcmp(t, "n")) {
    const struct nodo *z;
    if (intero(rt, b, "derivato, nodo", 0, (int64_t)quanti - 1, &n)) return -1;
    z = &rt->nodi[x->nodi + n];
    *g = fnx_op_regola(z->op) == REGOLA_COST ? (struct arg){1, z->off, z->w} : (struct arg){0, z->off, z->w};
    return 0;
  }
  if (!strcmp(t, "r")) {
    const struct nome *y;
    struct prendi *p = &rt->prendi[c->nprendi];
    struct registro *r;
    int h;
    if (testo(rt, b, nome, &s)) return -1;
    if ((h = trova(rt, FNXRT_STATO, s)) < 0 || (y = &rt->nomi[h])->tipo == FNXRT_MEMORIA)
      return VIOLA("derivato %.300s: legge %.300s, che non è un registro", nome, s);
    *p = y->tipo == FNXRT_PARTE ? (struct prendi){0, c->off, rt->parti[y->i].bit, rt->parti[y->i].w} : (struct prendi){0, c->off, 0, rt->reg[y->i].w};
    r = &rt->reg[y->tipo == FNXRT_PARTE ? rt->parti[y->i].reg : y->i];
    if (r->derivato && r->cache == SIZE_MAX) return VIOLA("derivato %.300s: legge %.300s, che viene dopo o è lui (ISA §8)", nome, s);
    if (r->cache == SIZE_MAX) {
      r->cache = rt->ncache;
      rt->ncache += parole32(r->w);
      rt->letti[rt->nletti++] = (uint32_t)(r - rt->reg);
    }
    p->cache = r->cache;
    *g = (struct arg){0, c->off, p->w};
    c->off += parole32(p->w);
    c->nprendi++;
    return 0;
  }
  return VIOLA("derivato %.300s: argomento \"%.20s\" sconosciuto", nome, t);
}

/* livello di un cono: uno più del più alto dei derivati che legge */
static uint32_t livello(const fnxrt *rt, const struct derivato *x, const uint32_t *di) {
  uint32_t l = 0;
  for (size_t i = x->prendi; i < x->prendi + x->nprendi; i++)
    if (di[rt->prendi[i].cache] > l) l = di[rt->prendi[i].cache];
  return l + 1;
}

/* le larghezze che la regola FNX-IR vuole (fase1/fnxir/fnx.py, _controlla_larghezze). Le costanti prendono la loro da lì */
static int larghezze(fnxrt *rt, struct coni *c, const struct nodo *z, uint32_t i, struct arg *g, const int *k, const char *nome) {
  int regola = fnx_op_regola(z->op);
  uint32_t vuole[3] = {0, 0, 0};                /* 0: qualunque */
  switch (regola) {
  case REGOLA_UGUALI: vuole[0] = vuole[1] = z->w; break;
  case REGOLA_SPOSTA: vuole[0] = z->w; break;
  case REGOLA_MUX: vuole[0] = 1; vuole[1] = vuole[2] = z->w; break;
  case REGOLA_CONFRONTO: case REGOLA_SEGNO:
    if (z->w != 1) return VIOLA("derivato %.300s, nodo %u: un confronto ha 1 bit", nome, i);
    if (k[0] && k[1]) {
      if (regola == REGOLA_SEGNO) return VIOLA("derivato %.300s, nodo %u: confronto con segno fra due costanti senza larghezza", nome, i);
    } else vuole[0] = vuole[1] = g[k[0] ? 1 : 0].w;
    break;
  case REGOLA_PEZZO:
    if (!k[0] && (uint64_t)z->i0 + z->w > g[0].w) return VIOLA("derivato %.300s, nodo %u: extract fuori dal valore", nome, i);
    break;
  case REGOLA_REPL:
    if (k[0]) return VIOLA("derivato %.300s, nodo %u: repl di una costante senza larghezza", nome, i);
    if (z->w % g[0].w) return VIOLA("derivato %.300s, nodo %u: repl con una larghezza non multipla", nome, i);
    break;
  }
  for (uint32_t a = 0; a < z->nargs; a++) {
    if (!vuole[a]) continue;
    if (k[a] ? allarga(rt, c, &g[a], vuole[a], nome) : 0) return -1;
    if (g[a].w != vuole[a]) return VIOLA("derivato %.300s, nodo %u: %u bit invece di %u", nome, i, g[a].w, vuole[a]);
  }
  return 0;
}

static int un_nodo(fnxrt *rt, struct coni *c, struct derivato *x, uint32_t i, uint32_t v) {
  const char *nome = rt->reg[x->reg].nome, *s;
  struct nodo *z = &rt->nodi[c->nnodi];
  uint32_t a, w, args, interi, k, somma = 0;
  struct arg *g = &rt->args[c->nargs];
  int regola, kk[3] = {0, 0, 0};
  if (X(v).tipo != J_LISTA || X(v).n != 4) return VIOLA("derivato %.300s, nodo %u: serve [operazione, larghezza, argomenti, interi]", nome, i);
  a = fnx_json_figlio(D, v);
  w = X(a).segue;
  args = X(w).segue;
  interi = X(args).segue;
  if (testo(rt, a, nome, &s) || intero(rt, w, "derivato, larghezza di un nodo", 1, LARGHEZZA_MASSIMA, &z->w)) return -1;
  if ((z->op = fnx_op_cerca(s)) < 0) return VIOLA("derivato %.300s, nodo %u: operazione %.40s sconosciuta", nome, i, s);
  if (z->w > LARGHEZZA_NODO) return fnx_errore(rt, FNXRT_ENONADATTO, "derivato %.300s, nodo %u: %u bit, questa libreria ne regge %u", nome, i, z->w, LARGHEZZA_NODO), -1;
  regola = fnx_op_regola(z->op);
  if (X(args).tipo != J_LISTA || X(interi).tipo != J_LISTA || (fnx_op_args(z->op) >= 0 ? X(args).n != (uint32_t)fnx_op_args(z->op) : !X(args).n) ||
      X(interi).n != (regola == REGOLA_COST || regola == REGOLA_PEZZO)) return VIOLA("derivato %.300s, nodo %u: argomenti di %s sbagliati", nome, i, s);
  z->args = c->nargs;
  z->nargs = X(args).n;
  c->nargs += z->nargs;
  if (z->w > c->w) c->w = z->w;
  if (regola == REGOLA_COST) {
    struct arg q;
    if (costante(rt, c, fnx_json_figlio(D, interi), nome, &q) || allarga(rt, c, &q, z->w, nome)) return -1;
    z->off = q.off;
    c->nnodi++;
    return 0;
  }
  if (regola == REGOLA_PEZZO && intero(rt, fnx_json_figlio(D, interi), "derivato, extract", 0, UINT32_MAX, &z->i0)) return -1;
  k = fnx_json_figlio(D, args);
  for (uint32_t q = 0; q < z->nargs; q++, k = X(k).segue) {
    int cost;
    if (argomento(rt, c, x, i, k, &g[q], &cost)) return -1;
    if (regola == REGOLA_CONCAT) {
      if (cost) return VIOLA("derivato %.300s, nodo %u: concat di una costante senza larghezza", nome, i);
      if (g[q].w > z->w - somma) return VIOLA("derivato %.300s, nodo %u: concat più largo di %u bit", nome, i, z->w);
      somma += g[q].w;
    } else kk[q] = cost;
  }
  if (regola == REGOLA_CONCAT ? somma != z->w : 0) return VIOLA("derivato %.300s, nodo %u: concat di %u bit invece di %u", nome, i, somma, z->w);
  if (regola != REGOLA_CONCAT && larghezze(rt, c, z, i, g, kk, nome)) return -1;
  z->off = c->off;
  c->off += parole32(z->w);
  c->nnodi++;
  return 0;
}

static int un_derivato(fnxrt *rt, struct coni *c, uint32_t v) {
  struct derivato *x = &rt->der[rt->nder];
  const char *s, *nome;
  uint32_t nodi, i = 0;
  int k;
  if (testo(rt, fnx_json_cerca(D, v, "registro"), "derivati", &nome) || testo(rt, fnx_json_cerca(D, v, "memoria"), "derivati", &s)) return -1;
  x->reg = rt->nomi[trova(rt, FNXRT_STATO, nome)].i;            /* già controllato */
  if ((k = trova(rt, FNXRT_STATO, s)) < 0 || rt->nomi[k].tipo != FNXRT_MEMORIA) return VIOLA("derivato %.300s: %.300s non è una memoria", nome, s);
  x->mem = rt->nomi[k].i;
  if (rt->mem[x->mem].w != rt->reg[x->reg].w) return VIOLA("derivato %.300s: ha %u bit e la memoria %u", nome, rt->reg[x->reg].w, rt->mem[x->mem].w);
  if (cerca_tipo(rt, v, nome, "nodi", J_LISTA, &nodi)) return -1;
  x->nodi = c->nnodi;
  x->prendi = c->nprendi;
  c->off = 0;
  for (uint32_t z = fnx_json_figlio(D, nodi); z; z = X(z).segue)
    if (un_nodo(rt, c, x, i++, z)) return -1;
  if (argomento(rt, c, x, i, fnx_json_cerca(D, v, "indirizzo"), &x->ind, &k)) return -1;
  x->nnodi = c->nnodi - x->nodi;
  x->nprendi = c->nprendi - x->prendi;
  if (c->off > rt->nconti) rt->nconti = c->off;
  rt->reg[x->reg].cache = rt->ncache;           /* da qui in poi i coni dopo lo possono leggere */
  rt->ncache += parole32(rt->reg[x->reg].w);
  rt->nder++;
  return 0;
}

static int derivati(fnxrt *rt, uint32_t o) {
  struct coni c = {0};
  size_t nnodi = 0, nargs = 0, nmem = 0, nder;
  uint32_t *di, l = 0;
  if (!o) return 0;
  if (X(o).tipo != J_LISTA) return VIOLA("derivati: serve una lista");
  if (!(nder = X(o).n)) return 0;
  for (uint32_t v = fnx_json_figlio(D, o); v; v = X(v).segue) {     /* segna i derivati e conta lo spazio per nodi e argomenti */
    uint32_t nodi = fnx_json_cerca(D, v, "nodi");
    const char *s;
    int h;
    if (testo(rt, fnx_json_cerca(D, v, "registro"), "derivati", &s)) return -1;
    if ((h = trova(rt, FNXRT_STATO, s)) < 0 || rt->nomi[h].tipo != FNXRT_REGISTRO) return VIOLA("derivato %.300s: non è un registro", s);
    if (rt->reg[rt->nomi[h].i].derivato) return VIOLA("derivato %.300s ripetuto", s);
    rt->reg[rt->nomi[h].i].derivato = 1;
    nmem += rt->reg[rt->nomi[h].i].np;
    nargs++;                                    /* l'indirizzo */
    for (uint32_t z = nodi ? fnx_json_figlio(D, nodi) : 0; z; z = X(z).segue, nnodi++)
      for (uint32_t a = fnx_json_figlio(D, z); a; a = X(a).segue)
        if (X(a).tipo == J_LISTA) nargs += X(a).n;
  }
  rt->der = calloc(nder, sizeof *rt->der);
  rt->ord = calloc(nder, sizeof *rt->ord);
  rt->nodi = calloc(nnodi + 1, sizeof *rt->nodi);
  rt->args = calloc(nargs, sizeof *rt->args);
  rt->prendi = calloc(nargs, sizeof *rt->prendi);
  rt->letti = calloc(rt->nreg, sizeof *rt->letti);
  rt->lmem.x = calloc(nmem, sizeof *rt->lmem.x);
  if (!rt->der || !rt->ord || !rt->nodi || !rt->args || !rt->prendi || !rt->letti || !rt->lmem.x) return fnx_memoria(rt), -1;
  for (uint32_t v = fnx_json_figlio(D, o); v; v = X(v).segue)
    if (un_derivato(rt, &c, v)) return -1;
  rt->cache = malloc(4 * (rt->ncache + 1));
  rt->conti = malloc(4 * (rt->nconti + fnx_op_lavoro(c.w) + 1));
  di = calloc(rt->ncache + 1, sizeof *di);      /* livello di chi sta in quel posto della cache: 0 se non è un derivato */
  if (!rt->cache || !rt->conti || !di) {
    free(di);
    return fnx_memoria(rt), -1;
  }
  for (size_t i = 0; i < rt->nder; i++) {
    struct derivato *x = &rt->der[i];
    x->livello = di[rt->reg[x->reg].cache] = livello(rt, x, di);
    if (x->livello > l) l = x->livello;
  }
  free(di);
  for (size_t n = 0, v = 1; v <= l; v++)        /* nell'ordine del file dentro ogni livello */
    for (size_t i = 0; i < rt->nder; i++)
      if (rt->der[i].livello == v) rt->ord[n++] = (uint32_t)i;
  return 0;
}

/* ---- apertura ---- */
/* tutto un file. Il primo byte si prova a leggere subito: di una cartella ftell dà una lunghezza senza senso */
static int leggi_file(fnxrt *rt, const char *programma, const char *coda, char **t, size_t *n) {
  size_t m = strlen(programma) + strlen(coda) + 1;
  char *nome = malloc(m);
  FILE *f;
  long lungo = -1;
  int e = FNXRT_OK;
  if (!nome) return fnx_memoria(rt);
  snprintf(nome, m, "%s%s", programma, coda);
  if (!(f = fopen(nome, "rb")) || fseek(f, 0, SEEK_END) || (lungo = ftell(f)) < 0 || fseek(f, 0, SEEK_SET) || (lungo && fgetc(f) == EOF) || fseek(f, 0, SEEK_SET))
    e = fnx_errore(rt, FNXRT_EFILE, "%.400s: non si legge", nome);
  else if (!(*t = malloc((size_t)lungo + 1))) e = fnx_memoria(rt);
  else {
    *n = (size_t)lungo;
    if (fread(*t, 1, *n, f) != *n) e = fnx_errore(rt, FNXRT_EFILE, "%.400s: non si legge fino in fondo", nome);
  }
  if (f) fclose(f);
  free(nome);
  return e;
}

/* i core, e i programmi uno dopo l'altro nel file binario (ISA §8) */
static int core(fnxrt *rt, struct mappa *m, uint32_t o, size_t nistr) {
  size_t atteso = 0;
  for (uint32_t k = fnx_json_figlio(D, o); k; k = X(k).segue) {
    uint32_t f, c, i, n;
    if (campo(rt, k, "core", "fpga", 0, (int64_t)m->F - 1, &f) || campo(rt, k, "core", "core", 0, (int64_t)m->core - 1, &c) ||
        campo(rt, k, "core", "inizio", 0, UINT32_MAX, &i) || campo(rt, k, "core", "lunghezza", 0, UINT32_MAX, &n)) return -1;
    if (m->ce[f * m->core + c]) return VIOLA("core [%u, %u] ripetuto", f, c);
    m->ce[f * m->core + c] = 1;
    if (i != atteso || n > nistr - atteso) return VIOLA("core [%u, %u]: il suo programma non segue quello prima, o esce dal file binario", f, c);
    atteso += n;
  }
  if (atteso != nistr) return VIOLA("il file binario ha %zu istruzioni in più", nistr - atteso);
  return 0;
}

static int documento(fnxrt *rt, struct mappa *m, size_t nistr) {
  static const char *const obbligo[] = {"registri", "uscite", "memorie", "ingressi"};
  uint32_t v, nx, ny, k, o[4], p = fnx_json_cerca(D, 0, "pacchi"), lista;
  size_t nposti = 0, mt = 16, ms = 16;
  if (X(0).tipo != J_OGGETTO) return VIOLA("il documento non è un oggetto");
  if (campo(rt, 0, "programma", "isa", 0, INT32_MAX, &v)) return -1;
  if (v != 4) return VIOLA("isa %u: serve la 4", v);
  if (campo(rt, 0, "programma", "voli", 1, 2, &v)) return -1;
  if (v != 1) return fnx_errore(rt, FNXRT_ENONADATTO, "voli = %u: questa libreria regge solo 1", v), -1;
  if (campo(rt, 0, "programma", "F", 1, 8, &m->F) || campo(rt, 0, "programma", "NX", 1, 2048, &nx) || campo(rt, 0, "programma", "NY", 1, 2048, &ny) ||
      campo(rt, 0, "programma", "R", 1, 2048, &m->R) || campo(rt, 0, "programma", "W", 1, 32768, &m->W)) return -1;
  if (nx * ny > 2048) return VIOLA("NX x NY = %u: più di 2048 core", nx * ny);
  m->core = nx * ny;
  if (!(m->ce = calloc((size_t)m->F * m->core, 1))) return fnx_memoria(rt), -1;
  if (cerca_tipo(rt, 0, "programma", "core", J_LISTA, &lista) || core(rt, m, lista, nistr)) return -1;
  for (int i = 0; i < 4; i++)
    if (cerca_tipo(rt, 0, "programma", obbligo[i], J_OGGETTO, &o[i])) return -1;
  if (p && X(p).tipo != J_OGGETTO) return VIOLA("pacchi: serve un oggetto");
  for (uint32_t i = 0; i < 2; i++)              /* quanti posti in tutto: al più uno per ogni lista da tre */
    for (k = o[i] + 1; k < (X(o[i]).segue ? X(o[i]).segue : D->n); k++) nposti += X(k).tipo == J_LISTA && X(k).n == 3;
  while (ms < 2 * nposti) ms *= 2;
  while (mt < 2 * ((size_t)X(o[0]).n + X(o[1]).n + X(o[2]).n + X(o[3]).n + (p ? X(p).n : 0))) mt *= 2;
  rt->reg = calloc((size_t)X(o[0]).n + 1, sizeof *rt->reg);
  rt->usc = calloc((size_t)X(o[1]).n + 1, sizeof *rt->usc);
  rt->mem = calloc((size_t)X(o[2]).n + 1, sizeof *rt->mem);
  rt->ing = calloc((size_t)X(o[3]).n + 1, sizeof *rt->ing);
  rt->parti = calloc((p ? (size_t)X(p).n : 0) + 1, sizeof *rt->parti);
  rt->posti = calloc(nposti + 1, sizeof *rt->posti);
  rt->nomi = calloc(mt / 2, sizeof *rt->nomi);
  rt->tab = calloc(mt, sizeof *rt->tab);
  m->stato.x = calloc(ms, sizeof *m->stato.x);
  if (!rt->reg || !rt->usc || !rt->mem || !rt->ing || !rt->parti || !rt->posti || !rt->nomi || !rt->tab || !m->stato.x) return fnx_memoria(rt), -1;
  rt->mtab = mt;
  m->stato.m = ms;
  return registri(rt, m, o[0]) || parti(rt, p) || uscite(rt, m, o[1]) || memorie(rt, m, o[2]) || ingressi(rt, o[3]) ||
         condizioni(rt, fnx_json_cerca(D, 0, "condizioni")) || derivati(rt, fnx_json_cerca(D, 0, "derivati")) ? -1 : 0;
}

static int apri(fnxrt *rt, const char *programma) {
  struct mappa m = {0};
  struct sha256 h;
  uint8_t bin[32];
  char *t = NULL, testo_err[FNX_TESTO + 1] = "", esa[65];
  const char *s;
  size_t n, nbin;
  uint32_t i;
  int e;
  if ((e = leggi_file(rt, programma, ".fnxp.json", &rt->json, &n)) || (e = leggi_file(rt, programma, ".fnxp.bin", &t, &nbin))) {
    free(t);
    return e;
  }
  rt->istr = (uint64_t *)malloc(nbin + 8);
  if (!rt->istr) {
    free(t);
    return fnx_memoria(rt);
  }
  for (size_t k = 0; k < nbin / 8; k++) {       /* parole da 64 bit, prima il byte più basso, su qualunque macchina */
    uint64_t w = 0;
    for (int b = 7; b >= 0; b--) w = w << 8 | (uint8_t)t[8 * k + (size_t)b];
    rt->istr[k] = w;
  }
  fnx_sha256_inizia(&h);
  fnx_sha256_aggiungi(&h, t, nbin);
  fnx_sha256_finisci(&h, bin);
  free(t);
  fnx_sha256_inizia(&h);                            /* l'impronta del programma: il JSON ha dentro lo sha256 del binario */
  fnx_sha256_aggiungi(&h, rt->json, n);
  fnx_sha256_finisci(&h, rt->impronta);
  if ((e = fnx_json_leggi(D, rt->json, n, testo_err, sizeof testo_err)))
    return e == 2 ? fnx_memoria(rt) : fnx_errore(rt, FNXRT_EPROGRAMMA, "%s", testo_err);
  for (i = 0; i < 32; i++) snprintf(esa + 2 * i, 3, "%02x", bin[i]);
  if (nbin % 8 || !(i = fnx_json_cerca(D, 0, "bin_sha256")) || testo(rt, i, "bin_sha256", &s) || strcmp(s, esa))
    return fnx_errore(rt, FNXRT_EPROGRAMMA, "il file binario non è quello scritto con questo JSON (bin_sha256)");
  e = documento(rt, &m, nbin / 8) ? 1 : 0;
  free(m.ce);
  free(m.stato.x);
  if (e) return rt->codice;
  if ((e = rt->s.programma(rt->s.x, D, rt->istr, nbin / 8, testo_err))) return fnx_strada_rotta(rt, e, "la strada non prende il programma", testo_err);
  for (i = 0; i < rt->nusc; i++) {
    rt->usc[i].banco = rt->s.arriva && !rt->s.arriva(rt->s.x, i) ? FNXRT_NESSUN_POSTO : rt->nbusc;
    if (rt->usc[i].banco != FNXRT_NESSUN_POSTO) rt->nbusc += parole32(rt->usc[i].w);
  }
  s = rt->s.avvisi ? rt->s.avvisi(rt->s.x) : NULL;
  rt->avvisi = malloc((s ? strlen(s) : 0) + 1);
  if (rt->avvisi) strcpy(rt->avvisi, s ? s : "");
  rt->gruppo = malloc(4 * NEL_GRUPPO);
  rt->toccato = calloc((size_t)rt->nreg + 1, sizeof *rt->toccato);
  rt->fermi = calloc(rt->nbing + 1, sizeof *rt->fermi);
  rt->ultimo = calloc(rt->nbing + 1, sizeof *rt->ultimo);
  if (!rt->avvisi || !rt->gruppo || !rt->toccato || !rt->fermi || !rt->ultimo) return fnx_memoria(rt);
  return 0;
}

int fnxrt_apri(fnxrt **out, const char *programma, const fnx_strada *strada) {
  fnxrt *rt;
  int e;
  if (!out) return FNXRT_EARGOMENTI;
  if (!(rt = *out = calloc(1, sizeof *rt))) return FNXRT_EMEMORIA;
  if (!programma || !strada || !strada->programma || !strada->carica || !strada->leggi || !strada->scrivi || !strada->scrivi_ciclo ||
      !strada->ingressi_fermi || !strada->corsa) return fnx_errore(rt, FNXRT_EARGOMENTI, "manca il nome del programma, la strada o una sua funzione");
  rt->s = *strada;
  if ((e = apri(rt, programma))) return e;
  rt->cond = DA_CARICARE;
  return FNXRT_OK;
}

void fnxrt_chiudi(fnxrt *rt) {
  if (!rt || rt->dentro) return;
  fnx_json_libera(&rt->doc);
  free(rt->json); free(rt->avvisi); free(rt->istr);
  free(rt->reg); free(rt->parti); free(rt->mem); free(rt->usc); free(rt->ing); free(rt->posti); free(rt->nomi); free(rt->tab);
  free(rt->der); free(rt->ord); free(rt->nodi); free(rt->args); free(rt->prendi); free(rt->costanti); free(rt->conti); free(rt->cache);
  free(rt->letti); free(rt->lmem.x); free(rt->gruppo); free(rt->toccato); free(rt->fuori); free(rt->fermi); free(rt->ultimo); free(rt->coda.v);
  free(rt);
}

const char *fnxrt_errore(const fnxrt *rt) { return rt ? rt->testo : "memoria dell'host finita"; }
const char *fnxrt_avvisi(const fnxrt *rt) { return rt->avvisi ? rt->avvisi : ""; }
uint64_t fnxrt_ciclo(const fnxrt *rt) { return rt->j; }

int fnxrt_imposta(fnxrt *rt, int che, uint64_t valore) {
  if (rt->dentro) return fnx_pronta(rt, 0);
  if (che != FNXRT_PEZZO || !valore || valore > UINT32_MAX) return fnx_errore(rt, FNXRT_EARGOMENTI, "un pezzo di corsa va da 1 a 2^32 - 1 cicli");
  rt->pezzo = (uint32_t)valore;
  return FNXRT_OK;
}

int fnxrt_quanti(const fnxrt *rt) { return rt->cond == ROTTA ? 0 : (int)rt->nnomi; }
int fnxrt_cerca(const fnxrt *rt, int classe, const char *nome) { return rt->cond == ROTTA || !nome ? -1 : trova(rt, classe, nome); }
int fnxrt_condizione(const fnxrt *rt, const char *nome) {
  for (int i = 0; nome && rt->cond != ROTTA && i < rt->ncnd; i++)
    if (!strcmp(nome, rt->cnd[i])) return i;
  return -1;
}
int fnxrt_info(const fnxrt *rt, int h, fnxrt_info_t *o) {
  const struct nome *n;
  if (h < 0 || h >= fnxrt_quanti(rt) || !o) return FNXRT_EARGOMENTI;
  n = &rt->nomi[h];
  *o = (fnxrt_info_t){n->nome, n->classe, n->tipo, 0, 1, FNXRT_NESSUN_POSTO, 0};
  switch (n->tipo) {
  case FNXRT_REGISTRO: o->larghezza = rt->reg[n->i].w; o->derivato = rt->reg[n->i].derivato; break;
  case FNXRT_PARTE: o->larghezza = rt->parti[n->i].w; o->derivato = rt->reg[rt->parti[n->i].reg].derivato; break;
  case FNXRT_MEMORIA: o->larghezza = rt->mem[n->i].w; o->profondita = rt->mem[n->i].voci; break;
  case FNXRT_PORTA_IN: o->larghezza = rt->ing[n->i].w; o->posto = rt->ing[n->i].banco; break;
  default: o->larghezza = rt->usc[n->i].w; o->posto = rt->usc[n->i].banco;
  }
  return FNXRT_OK;
}
size_t fnxrt_parole_ingressi(const fnxrt *rt) { return rt->nbing; }
size_t fnxrt_parole_uscite(const fnxrt *rt) { return rt->nbusc; }
