/* La corsa (ISA v4 §2.6, §5.5): divisa in pezzi, con il banco e la coda dei gruppi già dati (PROGETTO-runtime.md §3). */
#include "interno.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* un pezzo di corsa, visto dalle due funzioni che la strada chiama */
struct pezzo {
  fnxrt *rt;
  const fnxrt_banco *b;
  uint64_t j0, fine;
  uint16_t maschera;
  int flusso, reattivo;
  uint64_t gruppo, uscite;      /* il prossimo ciclo che la strada può chiedere, e consegnare */
  int fermo;                    /* le condizioni hanno fermato la macchina al ciclo uscite - 1 */
  int rotto;                    /* codice dell'errore del banco che la macchina ha raggiunto */
  int regole;                   /* codice, se la strada ha rotto le sue regole */
  uint64_t buoni;               /* cicli da contare */
  uint32_t parola;              /* dell'ultimo ciclo contato */
  char testo[FNX_TESTO];
};

void fnx_svuota_coda(struct coda *c) {
  c->primo = c->n = 0;
  c->errore = 0;
}

/* chiede al banco il gruppo del ciclo k, il primo che non è in coda. Se va male, in fondo alla coda resta l'errore. Il posto si
 * prende prima di chiamare: un gruppo dato dal banco non si può perdere */
static void chiedi(fnxrt *rt, const fnxrt_banco *b, uint64_t k) {
  struct coda *c = &rt->coda;
  uint32_t *v;
  if (c->primo + c->n == c->cap) {
    if (c->primo > c->cap / 2) {
      memmove(c->v, c->v + c->primo * rt->nbing, 4 * c->n * rt->nbing);
      c->primo = 0;
    } else {
      size_t cap = 2 * c->cap + 16;
      uint32_t *x = realloc(c->v, 4 * cap * rt->nbing + 4);
      if (!x) {
        c->errore = FNXRT_EMEMORIA;
        snprintf(c->testo, sizeof c->testo, "memoria dell'host finita");
        return;
      }
      c->v = x;
      c->cap = cap;
    }
  }
  v = c->v + (c->primo + c->n) * rt->nbing;
  memset(v, 0, 4 * rt->nbing);
  if (b->ingressi(b->x, k, v)) {
    c->errore = FNXRT_EBANCO;
    snprintf(c->testo, sizeof c->testo, "la funzione degli ingressi ha dato errore");
    return;
  }
  for (uint32_t i = 0; i < rt->ning; i++)
    if (troppo_largo(v + rt->ing[i].banco, rt->ing[i].w)) {
      c->errore = FNXRT_EBANCO;
      snprintf(c->testo, sizeof c->testo, "ingresso %.100s: bit accesi sopra la larghezza %u", rt->ing[i].nome, rt->ing[i].w);
      return;
    }
  c->n++;
}

static int regola(struct pezzo *p, int codice, const char *che, uint64_t k) {
  if (!p->regole) {
    p->regole = codice;
    snprintf(p->testo, sizeof p->testo, "%s (ciclo %llu)", che, (unsigned long long)k);
  }
  return 1;
}

static int dai_gruppo(void *n, uint64_t k, uint32_t *val) {
  struct pezzo *p = n;
  fnxrt *rt = p->rt;
  if (p->regole) return 1;
  if (!p->flusso) return regola(p, FNXRT_ESTRADA, "la strada chiede un gruppo in una corsa a ingressi fermi", k);
  if (k != p->gruppo || k == p->fine) return regola(p, FNXRT_ESTRADA, "la strada chiede un gruppo fuori ordine o oltre la fine", k);
  if (p->reattivo && k != p->uscite) return regola(p, FNXRT_ESTRADA, "la strada chiede un gruppo prima di dare le uscite del ciclo prima", k);
  p->gruppo++;
  if (!p->rotto) {
    uint64_t i = k - p->uscite;                 /* la coda parte dal primo ciclo non ancora fatto */
    if (i == rt->coda.n && !rt->coda.errore) chiedi(rt, p->b, k);
    if (i < rt->coda.n) memcpy(rt->ultimo, rt->coda.v + (rt->coda.primo + (size_t)i) * rt->nbing, 4 * rt->nbing);
  }                                             /* dopo un errore: si ripete l'ultimo gruppo buono */
  memcpy(val, rt->ultimo, 4 * rt->nbing);
  return 0;
}

static int ecco_uscite(void *n, uint64_t k, const uint32_t *val, uint32_t parola) {
  struct pezzo *p = n;
  fnxrt *rt = p->rt;
  if (p->regole) return 1;
  if (k != p->uscite || k == p->fine) return regola(p, FNXRT_ESTRADA, "la strada dà uscite fuori ordine o oltre la fine", k);
  if (p->fermo) return regola(p, FNXRT_ESTRADA, "la strada dà uscite dopo la fermata", k);
  if (p->flusso && k >= p->gruppo) return regola(p, FNXRT_ESTRADA, "la strada dà uscite di un ciclo senza i suoi ingressi", k);
  if (parola >> rt->ncnd) return regola(p, FNXRT_EMACCHINA, "la parola delle condizioni ne ha una che il programma non ha", k);
  p->uscite++;
  p->fermo = (parola & p->maschera) != 0;
  if (p->rotto) return 0;
  if (p->flusso) {
    if (!rt->coda.n) {                          /* la macchina è arrivata al ciclo dell'errore */
      p->rotto = rt->coda.errore;
      snprintf(p->testo, sizeof p->testo, "banco, ingressi del ciclo %llu: %.200s", (unsigned long long)k, rt->coda.testo);
      return 0;
    }
    rt->coda.primo++;
    rt->coda.n--;
  }
  for (uint32_t i = 0; i < rt->nusc; i++)
    if (rt->usc[i].banco != FNXRT_NESSUN_POSTO && troppo_largo(val + rt->usc[i].banco, rt->usc[i].w)) {
      char che[160];
      snprintf(che, sizeof che, "uscita %.100s: bit accesi sopra la larghezza", rt->usc[i].nome);
      return regola(p, FNXRT_EMACCHINA, che, k);
    }
  p->buoni++;
  p->parola = parola;
  if (p->b && p->b->uscite && p->b->uscite(p->b->x, k, val)) {
    p->rotto = FNXRT_EBANCO;
    snprintf(p->testo, sizeof p->testo, "banco, uscite del ciclo %llu: la sua funzione ha dato errore", (unsigned long long)k);
  }
  return 0;
}

/* gli ingressi fermi ci sono tutti? */
static int fermi_pronti(fnxrt *rt) {
  if (fnxrt_gruppi_in_coda(rt))
    return fnx_errore(rt, FNXRT_ESTATO, "ci sono %zu gruppi in coda: una corsa a ingressi fermi li perderebbe (fnxrt_scarta_gruppi)", fnxrt_gruppi_in_coda(rt));
  for (uint32_t i = 0; i < rt->ning; i++)
    if (!rt->ing[i].dato) return fnx_errore(rt, FNXRT_ESTATO, "ingresso %.100s: serve fnxrt_ingresso prima di una corsa a ingressi fermi", rt->ing[i].nome);
  return 0;
}

/* un pezzo di N cicli. Aggiunge i cicli a `o`; torna 0, o un codice con il testo */
static int un_pezzo(fnxrt *rt, uint32_t N, uint16_t maschera, const fnxrt_banco *b, fnxrt_esito *o) {
  struct pezzo p = {.rt = rt, .b = b, .j0 = rt->j, .fine = rt->j + N, .maschera = maschera, .gruppo = rt->j, .uscite = rt->j};
  fnx_corsa c;
  uint32_t fatti = 0;
  char testo[FNX_TESTO] = "";
  int e;
  p.flusso = b && b->ingressi;
  p.reattivo = p.flusso && b->reattivo;
  if (p.flusso) {                               /* il primo gruppo prima di partire: un errore qui lascia tutto com'è */
    if (!rt->coda.n && !rt->coda.errore) chiedi(rt, b, rt->j);
    if (!rt->coda.n) {
      e = fnx_errore(rt, rt->coda.errore, "banco, ingressi del ciclo %llu: %.200s", (unsigned long long)rt->j, rt->coda.testo);
      rt->coda.errore = 0;                      /* dato: chi riprova si vede chiedere di nuovo questo ciclo */
      return e;
    }
    for (uint32_t i = 0; i < rt->ning; i++) rt->ing[i].dato = 0;
  } else if (rt->fermi_da_scrivere) {
    if ((e = rt->s.ingressi_fermi(rt->s.x, rt->fermi, testo))) return fnx_strada_rotta(rt, e, "scrittura degli ingressi fermi", testo);
    rt->fermi_da_scrivere = 0;
  }
  c = (fnx_corsa){rt->j, N, maschera, !p.flusso, p.reattivo, &p, dai_gruppo, ecco_uscite};
  e = rt->s.corsa(rt->s.x, &c, &fatti, testo);
  if (p.regole) return fnx_strada_rotta(rt, p.regole, "corsa", p.testo);
  if (e) return fnx_strada_rotta(rt, e, "corsa", testo);
  if (fatti != p.uscite - p.j0) return fnx_strada_rotta(rt, FNXRT_ESTRADA, "corsa", "la strada conta cicli diversi da quelli che ha consegnato");
  if (fatti != N && !p.fermo) return fnx_strada_rotta(rt, FNXRT_ESTRADA, "corsa", "finita prima senza una condizione della maschera");
  rt->j += p.buoni;
  o->fatti += p.buoni;
  if (p.buoni) {
    o->parola = rt->ncnd ? (int)p.parola : -1;
    o->fermata = (p.parola & maschera) != 0;
  }
  if (p.rotto) {
    rt->cond = DA_RIMETTERE;
    fnx_svuota_coda(&rt->coda);
    return fnx_errore(rt, p.rotto, "%s", p.testo);
  }
  return 0;
}

int fnxrt_corri(fnxrt *rt, uint64_t n, uint16_t maschera, const fnxrt_banco *b, fnxrt_esito *esito) {
  fnxrt_esito qui, *o = esito ? esito : &qui;
  uint32_t pezzo;
  int e;
  *o = (fnxrt_esito){0, 0, -1};
  if ((e = fnx_pronta(rt, 0))) return e;
  if (maschera >> rt->ncnd) return fnx_errore(rt, FNXRT_EARGOMENTI, "maschera 0x%x: il programma ha %d condizioni", maschera, rt->ncnd);
  if (b && b->reattivo && !b->ingressi) return fnx_errore(rt, FNXRT_EARGOMENTI, "banco reattivo senza la funzione degli ingressi");
  if (n > UINT64_MAX - rt->j) return fnx_errore(rt, FNXRT_EARGOMENTI, "il numero del ciclo passerebbe 2^64");
  if (!n) return FNXRT_OK;
  if (!(b && b->ingressi) && (e = fermi_pronti(rt))) return e;
  pezzo = rt->pezzo ? rt->pezzo : b && (b->ingressi || b->uscite) ? 65536 : UINT32_MAX;
  rt->dentro = 1;
  while (n && !o->fermata && !e) {
    uint64_t prima = o->fatti;
    e = un_pezzo(rt, n < pezzo ? (uint32_t)n : pezzo, maschera, b, o);
    n -= o->fatti - prima;
  }
  rt->dentro = 0;
  return e;
}

int fnxrt_ingresso(fnxrt *rt, int h, const uint32_t *val) {
  struct ingresso *x;
  int e = fnx_pronta(rt, 0);
  if (e) return e;
  if (h < 0 || h >= fnxrt_quanti(rt) || rt->nomi[h].classe != FNXRT_INGRESSO || !val) return fnx_errore(rt, FNXRT_EARGOMENTI, "il numero %d non è di un ingresso", h);
  x = &rt->ing[rt->nomi[h].i];
  if (troppo_largo(val, x->w)) return fnx_errore(rt, FNXRT_EARGOMENTI, "%.100s: bit accesi sopra la larghezza %u", x->nome, x->w);
  memcpy(rt->fermi + x->banco, val, 4 * (size_t)parole32(x->w));
  x->dato = rt->fermi_da_scrivere = 1;
  return FNXRT_OK;
}

size_t fnxrt_gruppi_in_coda(const fnxrt *rt) { return rt->coda.n + (rt->coda.errore != 0); }
int fnxrt_scarta_gruppi(fnxrt *rt) {
  int e = fnx_pronta(rt, 0);
  if (!e) fnx_svuota_coda(&rt->coda);
  return e;
}

int fnxrt_carica(fnxrt *rt) {
  char testo[FNX_TESTO] = "";
  int e;
  if (rt->dentro || rt->cond == ROTTA) return fnx_pronta(rt, 0);
  if ((e = rt->s.carica(rt->s.x, testo))) return fnx_strada_rotta(rt, e, "caricamento", testo);
  rt->j = 0;
  rt->cond = BUONA;
  fnx_svuota_coda(&rt->coda);
  for (uint32_t i = 0; i < rt->ning; i++) rt->ing[i].dato = 0;
  return FNXRT_OK;
}
