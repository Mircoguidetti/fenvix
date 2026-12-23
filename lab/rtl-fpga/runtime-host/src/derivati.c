/* Registri derivati (ISA v4 §6.3): le operazioni FNX-IR sull'host e il ricalcolo dopo un deposito. */
#include "interno.h"
#include <string.h>

/* stessa tabella di fase1/fnxir/ops.py, senza memr: nei coni una lettura è un altro registro derivato */
enum { AND, OR, XOR, ADD, SUB, MUL, DIVU, DIVS, MODU, MODS, SHL, SHRU, SHRS, EQ, NE, ULT, ULE, UGT, UGE, SLT, SLE, SGT, SGE,
       MUX, EXTRACT, CONCAT, REPL, CONST, QUANTE };
static const struct { char nome[8]; int args, regola; } OPS[QUANTE] = {
  {"and", 2, REGOLA_UGUALI}, {"or", 2, REGOLA_UGUALI}, {"xor", 2, REGOLA_UGUALI}, {"add", 2, REGOLA_UGUALI},
  {"sub", 2, REGOLA_UGUALI}, {"mul", 2, REGOLA_UGUALI}, {"divu", 2, REGOLA_UGUALI}, {"divs", 2, REGOLA_UGUALI},
  {"modu", 2, REGOLA_UGUALI}, {"mods", 2, REGOLA_UGUALI}, {"shl", 2, REGOLA_SPOSTA}, {"shru", 2, REGOLA_SPOSTA},
  {"shrs", 2, REGOLA_SPOSTA}, {"eq", 2, REGOLA_CONFRONTO}, {"ne", 2, REGOLA_CONFRONTO}, {"ult", 2, REGOLA_CONFRONTO},
  {"ule", 2, REGOLA_CONFRONTO}, {"ugt", 2, REGOLA_CONFRONTO}, {"uge", 2, REGOLA_CONFRONTO}, {"slt", 2, REGOLA_SEGNO},
  {"sle", 2, REGOLA_SEGNO}, {"sgt", 2, REGOLA_SEGNO}, {"sge", 2, REGOLA_SEGNO}, {"mux", 3, REGOLA_MUX},
  {"extract", 1, REGOLA_PEZZO}, {"concat", -1, REGOLA_CONCAT}, {"repl", 1, REGOLA_REPL}, {"const", 0, REGOLA_COST}};

int fnx_op_cerca(const char *nome) {
  for (int i = 0; i < QUANTE; i++)
    if (!strcmp(nome, OPS[i].nome)) return i;
  return -1;
}
int fnx_op_args(int op) { return OPS[op].args; }
int fnx_op_regola(int op) { return OPS[op].regola; }
size_t fnx_op_lavoro(uint32_t w) { return 4 * ((size_t)parole32(w) + 1); }

static void taglia(uint32_t *d, uint32_t w) {
  if (w % 32) d[w / 32] &= (1u << w % 32) - 1;
}
static int segno(const uint32_t *a, uint32_t w) { return a[(w - 1) / 32] >> (w - 1) % 32 & 1; }

/* confronto senza segno di numeri con larghezze anche diverse: -1, 0, 1 */
static int confronta(const uint32_t *a, uint32_t na, const uint32_t *b, uint32_t nb) {
  for (uint32_t i = na > nb ? na : nb; i--;) {
    uint32_t x = i < na ? a[i] : 0, y = i < nb ? b[i] : 0;
    if (x != y) return x < y ? -1 : 1;
  }
  return 0;
}
/* d = a + (b ^ nega) + nega */
static void somma(uint32_t *d, const uint32_t *a, const uint32_t *b, int nega, uint32_t w) {
  uint64_t r = (uint64_t)nega;
  uint32_t m = nega ? UINT32_MAX : 0;
  for (uint32_t i = 0; i < parole32(w); i++) {
    r += (uint64_t)(a ? a[i] : 0) + (b[i] ^ m);
    d[i] = (uint32_t)r;
    r >>= 32;
  }
  taglia(d, w);
}

void fnx_estrai(uint32_t *d, const uint32_t *a, uint32_t bit, uint32_t w) {
  uint32_t q = bit / 32, s = bit % 32, n = parole32(w), ultima = (uint32_t)(((uint64_t)bit + w - 1) / 32);
  for (uint32_t i = 0; i < n; i++) d[i] = a[q + i] >> s | (s && q + i < ultima ? a[q + i + 1] << (32 - s) : 0);
  taglia(d, w);
}
void fnx_metti(uint32_t *d, const uint32_t *a, uint32_t bit, uint32_t w) {
  for (uint32_t i = 0; i < w;) {                /* fino al confine più vicino, in d o in a */
    uint32_t p = bit + i, n = 32 - (p % 32 > i % 32 ? p % 32 : i % 32), m;
    if (n > w - i) n = w - i;
    m = (n == 32 ? UINT32_MAX : (1u << n) - 1);
    d[p / 32] = (d[p / 32] & ~(m << p % 32)) | (a[i / 32] >> i % 32 & m) << p % 32;
    i += n;
  }
}

/* quoziente e resto senza segno, un bit alla volta; r ha una parola in più */
static void dividi(uint32_t *q, uint32_t *r, const uint32_t *a, const uint32_t *b, uint32_t w) {
  uint32_t n = parole32(w);
  memset(q, 0, 4 * (size_t)n);
  memset(r, 0, 4 * ((size_t)n + 1));
  for (uint32_t i = w; i--;) {
    for (uint32_t k = n; k; k--) r[k] = r[k] << 1 | r[k - 1] >> 31;
    r[0] = r[0] << 1 | (a[i / 32] >> i % 32 & 1);
    if (confronta(r, n + 1, b, n) >= 0) {
      uint64_t p = 1;
      for (uint32_t k = 0; k < n; k++) {        /* la parola in più si accende solo all'ultimo bit: poi non serve */
        p += (uint64_t)r[k] + ~b[k];
        r[k] = (uint32_t)p;
        p >>= 32;
      }
      q[i / 32] |= 1u << i % 32;
    }
  }
}

static void divisione(int op, uint32_t w, const uint32_t *a, const uint32_t *b, uint32_t *d, uint32_t *lavoro) {
  uint32_t n = parole32(w), *x = lavoro, *y = x + n + 1, *q = y + n + 1, *r = q + n + 1;
  int s = op == DIVS || op == MODS, resto = op == MODU || op == MODS, sa = s && segno(a, w), sb = s && segno(b, w);
  size_t byte = 4 * (size_t)n;
  memset(d, 0, byte);
  if (!confronta(b, n, d, n)) return;           /* per 0: 0, come ops.py */
  if (sa) somma(x, NULL, a, 1, w);
  else memcpy(x, a, byte);
  if (sb) somma(y, NULL, b, 1, w);
  else memcpy(y, b, byte);
  /* minimo / -1 a 32 e 64 bit: 0, come Verilator (ops.py). x è il minimo solo se resta negativo dopo il cambio di segno */
  if ((w == 32 || w == 64) && sa && sb && segno(x, w)) {
    d[0] = 1;
    if (!confronta(y, n, d, n)) {
      d[0] = 0;
      return;
    }
  }
  dividi(q, r, x, y, w);
  if (resto ? sa : sa != sb) somma(d, NULL, resto ? r : q, 1, w);
  else memcpy(d, resto ? r : q, byte);
}

static void sposta(int op, uint32_t w, const uint32_t *a, const uint32_t *b, uint32_t wb, uint32_t *d) {
  uint32_t n = parole32(w), k = b[0], q, s, pieno = op == SHRS && segno(a, w) ? UINT32_MAX : 0;
  for (uint32_t i = 1; i < parole32(wb); i++)
    if (b[i]) k = w;
  if (k > w) k = w;
  q = k / 32;
  s = k % 32;
  if (op == SHL) {
    for (uint32_t i = 0; i < n; i++)
      d[i] = i < q ? 0 : a[i - q] << s | (s && i > q ? a[i - q - 1] >> (32 - s) : 0);
  } else {
    for (uint32_t i = 0; i < n; i++) {
      uint32_t x[2];
      for (uint32_t z = 0; z < 2; z++) {        /* le parole q + i e q + i + 1 di a esteso con il segno */
        uint64_t p = (uint64_t)q + i + z;
        x[z] = p < n ? a[p] : pieno;
        if (p == n - 1 && w % 32) x[z] |= pieno << w % 32;
      }
      d[i] = x[0] >> s | (s ? x[1] << (32 - s) : 0);
    }
  }
  if (k == w && op != SHRS) memset(d, 0, 4 * (size_t)n);
  taglia(d, w);
}

void fnx_op(int op, uint32_t w, const uint32_t *const *a, const uint32_t *wa, uint32_t i0, uint32_t *d, uint32_t *lavoro) {
  uint32_t n = parole32(w);
  int c;
  switch (op) {
  case AND: for (uint32_t i = 0; i < n; i++) d[i] = a[0][i] & a[1][i]; break;
  case OR: for (uint32_t i = 0; i < n; i++) d[i] = a[0][i] | a[1][i]; break;
  case XOR: for (uint32_t i = 0; i < n; i++) d[i] = a[0][i] ^ a[1][i]; break;
  case ADD: somma(d, a[0], a[1], 0, w); break;
  case SUB: somma(d, a[0], a[1], 1, w); break;
  case MUL:
    memset(d, 0, 4 * (size_t)n);
    for (uint32_t i = 0; i < n; i++) {
      uint64_t r = 0;
      for (uint32_t k = 0; i + k < n; k++) {
        r += (uint64_t)a[0][i] * a[1][k] + d[i + k];
        d[i + k] = (uint32_t)r;
        r >>= 32;
      }
    }
    taglia(d, w);
    break;
  case DIVU: case DIVS: case MODU: case MODS: divisione(op, w, a[0], a[1], d, lavoro); break;
  case SHL: case SHRU: case SHRS: sposta(op, w, a[0], a[1], wa[1], d); break;
  case MUX: memcpy(d, a[a[0][0] ? 1 : 2], 4 * (size_t)n); break;
  case EXTRACT:                                 /* un argomento ["k"] può essere più corto: sopra ci sono zeri */
    memset(d, 0, 4 * (size_t)n);
    if (i0 < wa[0]) fnx_estrai(d, a[0], i0, w < wa[0] - i0 ? w : wa[0] - i0);
    break;
  case REPL:
    for (uint32_t p = 0; p < w; p += wa[0]) fnx_metti(d, a[0], p, wa[0]);
    taglia(d, w);
    break;
  default:                                      /* confronti */
    c = confronta(a[0], parole32(wa[0]), a[1], parole32(wa[1]));
    if (op >= SLT && op <= SGE && segno(a[0], wa[0]) != segno(a[1], wa[1])) c = segno(a[0], wa[0]) ? -1 : 1;
    d[0] = op == EQ ? !c : op == NE ? c != 0 : op == ULT || op == SLT ? c < 0 : op == ULE || op == SLE ? c <= 0
         : op == UGT || op == SGT ? c > 0 : c >= 0;
  }
}

/* l'indirizzo di un derivato, dai registri nella cache. Torna un puntatore nei conti o nelle costanti */
static const uint32_t *indirizzo(fnxrt *rt, const struct derivato *x) {
  const uint32_t *base[2] = {rt->conti, rt->costanti};
  uint32_t *lavoro = rt->conti + rt->nconti;
  for (size_t i = x->prendi; i < x->prendi + x->nprendi; i++) {
    const struct prendi *p = &rt->prendi[i];
    fnx_estrai(rt->conti + p->off, rt->cache + p->cache, p->bit, p->w);
  }
  for (size_t i = x->nodi; i < x->nodi + x->nnodi; i++) {
    const struct nodo *z = &rt->nodi[i];
    if (OPS[z->op].regola == REGOLA_CONCAT) {   /* quanti argomenti si vuole; il primo sono i bit alti */
      uint32_t p = 0;
      for (uint32_t k = z->nargs; k--;) {
        const struct arg *g = &rt->args[z->args + k];
        fnx_metti(rt->conti + z->off, base[g->cost] + g->off, p, g->w);
        p += g->w;
      }
      taglia(rt->conti + z->off, z->w);
    } else if (OPS[z->op].regola != REGOLA_COST) {
      const uint32_t *a[3];
      uint32_t wa[3];
      for (uint32_t k = 0; k < z->nargs; k++) {
        const struct arg *g = &rt->args[z->args + k];
        a[k] = base[g->cost] + g->off;
        wa[k] = g->w;
      }
      fnx_op(z->op, z->w, a, wa, z->i0, rt->conti + z->off, lavoro);
    }
  }
  return base[x->ind.cost] + x->ind.off;
}

/* Rifà tutti i derivati leggendo la macchina. `leggi` ha i registri che servono ai coni, `scrivi` i posti dei derivati, tutti e due
 * con i valori nella cache. Un livello alla volta: in una catena il secondo usa il primo già rifatto (ISA §6.3). */
int fnx_ricalcola(fnxrt *rt, struct lista *leggi, struct lista *scrivi) {
  int e;
  if (!rt->nder) return 0;
  memset(rt->cache, 0, 4 * rt->ncache);
  if ((e = fnx_leggi_lista(rt, leggi, rt->cache))) return e;
  for (size_t i = 0; i < rt->nletti; i++) {
    const struct registro *r = &rt->reg[rt->letti[i]];
    if ((e = fnx_largo(rt, rt->cache + r->cache, r->w, r->nome))) return e;
  }
  for (size_t i = 0, fine; i < rt->nder; i = fine) {
    uint32_t livello = rt->der[rt->ord[i]].livello;
    rt->lmem.n = 0;
    for (fine = i; fine < rt->nder && rt->der[rt->ord[fine]].livello == livello; fine++) {
      const struct derivato *x = &rt->der[rt->ord[fine]];
      const struct memoria *m = &rt->mem[x->mem];
      const uint32_t *ind = indirizzo(rt, x);
      if (confronta(ind, parole32(x->ind.w), &m->voci, 1) < 0)   /* se no: fuori dalla memoria, vale 0 */
        for (uint32_t q = 0; q < m->ppv; q++)
          rt->lmem.x[rt->lmem.n++] = (struct acc){m->f, m->a + ind[0] * m->ppv + q, 2 * rt->reg[x->reg].cache + q};
    }
    if ((e = fnx_leggi_lista(rt, &rt->lmem, rt->cache))) return e;
    for (size_t k = i; k < fine; k++) {
      const struct registro *r = &rt->reg[rt->der[rt->ord[k]].reg];
      if ((e = fnx_largo(rt, rt->cache + r->cache, r->w, r->nome))) return e;
    }
  }
  return fnx_scrivi_lista(rt, scrivi, rt->cache);
}
