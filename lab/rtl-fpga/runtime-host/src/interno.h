/* Strutture del nucleo, comuni ai suoi file. Fuori da src/ non le usa nessuno, tranne le prove delle operazioni. */
#ifndef FNX_INTERNO_H
#define FNX_INTERNO_H
#include "../include/fnx_rt.h"
#include "json.h"

#define NEL_GRUPPO 32768u       /* parole di fila al più in una chiamata alla porta */

enum condizione { ROTTA, DA_CARICARE, BUONA, DA_RIMETTERE };    /* ROTTA: l'apertura è fallita */

/* Lo stato per nome sta in parole da 32 bit, un nome dopo l'altro: registri, uscite, memorie. `off` è il posto della prima. */
struct registro {
  const char *nome;
  uint32_t w, np, copie;        /* np parole da 16 bit; `copie` conta anche il padrone */
  size_t posti;                 /* in rt->posti: copie * np, il padrone per primo */
  size_t off;
  size_t cache;                 /* posto nella cache dei coni, SIZE_MAX se nessun cono lo legge e non è derivato */
  int derivato;
};
struct parte { const char *nome; uint32_t reg, bit, w; };
struct memoria { const char *nome; uint32_t f, a, w, ppv, voci; size_t off; };
struct uscita { const char *nome; uint32_t w, np; size_t posti, off, banco; };
struct ingresso { const char *nome; uint32_t w; size_t banco; int dato; };
struct nome { const char *nome; int classe, tipo; uint32_t i; };

/* un cono (`derivati` di ISA §8), pronto da calcolare */
struct arg { int cost; size_t off; uint32_t w; };               /* in rt->costanti o in rt->conti */
struct nodo { int op; uint32_t w, nargs, i0; size_t args, off; };
struct prendi { size_t cache, off; uint32_t bit, w; };          /* un registro, o una sua parte, dalla cache ai conti */
struct derivato { uint32_t reg, mem, livello; size_t prendi, nprendi, nodi, nnodi; struct arg ind; };

struct acc { uint32_t f, a; size_t v; };                        /* v: mezza parola (16 bit) del valore */
struct lista { struct acc *x; size_t n, cap; };                 /* chi la usa la parte da zero e fa free(x) */

struct coda {                   /* gruppi già dati dal banco, dal ciclo rt->j in poi */
  uint32_t *v;
  size_t primo, n, cap;         /* in gruppi */
  int errore;                   /* 0, o il codice dell'errore che sta in fondo, al ciclo j + n */
  char testo[FNX_TESTO];
};

struct fnxrt {
  enum condizione cond;
  int dentro;                   /* 1: siamo dentro una corsa, o una funzione del banco */
  int codice;                   /* dell'ultimo errore, con il suo testo */
  char testo[768];
  fnx_strada s;
  char *json, *avvisi;
  uint64_t *istr;
  struct fnx_json doc;
  uint8_t impronta[32];

  struct registro *reg; uint32_t nreg;
  struct parte *parti; uint32_t nparti;
  struct memoria *mem; uint32_t nmem;
  struct uscita *usc; uint32_t nusc;
  struct ingresso *ing; uint32_t ning;
  const char *cnd[16]; int ncnd;
  fnx_posto *posti; size_t nposti;
  struct nome *nomi; uint32_t nnomi;
  uint32_t *tab; size_t mtab;                                   /* da (classe, nome) al numero + 1 */
  size_t nstato;                                                /* parole di tutto lo stato */
  size_t nbing, nbusc;                                          /* parole dei dati del banco */

  struct derivato *der; size_t nder;
  uint32_t *ord;                                                /* derivati in ordine di livello */
  struct nodo *nodi; struct arg *args; struct prendi *prendi;
  uint32_t *costanti, *conti, *cache;
  size_t ncache, nconti;
  uint32_t *letti; size_t nletti;                               /* registri che i coni leggono e non sono derivati */
  struct lista lmem;                                            /* spazio già preso per le letture di un livello */

  uint32_t *gruppo;                                             /* NEL_GRUPPO parole */
  uint32_t *toccato;                                            /* un posto per registro, a 0 fuori da un deposito */
  fnx_posto *fuori; size_t cfuori;

  uint64_t j;
  uint32_t *fermi; int fermi_da_scrivere;
  uint32_t *ultimo;                                             /* l'ultimo gruppo dato alla strada */
  struct coda coda;
  uint32_t pezzo;                                               /* 0: di serie */
};

struct fnxrt_foto {
  uint8_t impronta[32];
  uint64_t j;
  size_t nstato, ncoda, ngruppo;                                /* parole di stato, gruppi, parole per gruppo */
  int errore;                                                   /* 1: dopo i gruppi c'è un errore del banco */
  uint32_t v[];                                                 /* stato, poi gruppi */
};

static inline uint32_t parole32(uint32_t w) { return w / 32 + (w % 32 != 0); }
static inline uint32_t parole16(uint32_t w) { return w / 16 + (w % 16 != 0); }
/* 1 se `v` ha un bit acceso sopra w */
static inline int troppo_largo(const uint32_t *v, uint32_t w) { return w % 32 && v[w / 32] >> w % 32; }
/* w bit da `bit` di a in d, e il contrario */
void fnx_estrai(uint32_t *d, const uint32_t *a, uint32_t bit, uint32_t w);
void fnx_metti(uint32_t *d, const uint32_t *a, uint32_t bit, uint32_t w);

/* mette il testo e torna `codice` */
int fnx_errore(fnxrt *rt, int codice, const char *f, ...) __attribute__((format(printf, 3, 4)));
int fnx_memoria(fnxrt *rt);
/* 0 se la condizione è buona (o anche da rimettere, con `pure_da_rimettere`) e non siamo dentro una corsa */
int fnx_pronta(fnxrt *rt, int pure_da_rimettere);
/* errore tornato dalla strada: aggiusta il codice, mette il testo, e la condizione diventa "da caricare" */
int fnx_strada_rotta(fnxrt *rt, int codice, const char *dove, const char *testo);

/* stato.c. Le funzioni `prepara` prendono memoria e non toccano la macchina */
int fnx_prepara(fnxrt *rt, struct lista *l, const fnx_posto *posti, uint32_t np, size_t parola, uint64_t k);   /* una copia */
int fnx_prepara_registro(fnxrt *rt, struct lista *l, uint32_t r, size_t parola, uint64_t k);                   /* tutte, e fuori */
int fnx_leggi_lista(fnxrt *rt, struct lista *l, uint32_t *v);   /* aggiunge i bit: v parte da 0 */
int fnx_scrivi_lista(fnxrt *rt, struct lista *l, const uint32_t *v);
int fnx_largo(fnxrt *rt, const uint32_t *v, uint32_t w, const char *nome);      /* bit sopra la larghezza letti dalla macchina */
void fnx_svuota_coda(struct coda *c);

/* derivati.c */
int fnx_op_cerca(const char *nome);
int fnx_op_args(int op);        /* quanti argomenti, -1 se quanti si vuole */
enum { REGOLA_UGUALI, REGOLA_SPOSTA, REGOLA_CONFRONTO, REGOLA_SEGNO, REGOLA_MUX, REGOLA_PEZZO, REGOLA_CONCAT, REGOLA_REPL, REGOLA_COST };
int fnx_op_regola(int op);
size_t fnx_op_lavoro(uint32_t w);       /* parole di `lavoro` che servono */
/* d = op(a...), tranne concat, che ha quanti argomenti vuole. Gli argomenti non hanno bit sopra la larghezza e d non è uno di loro */
void fnx_op(int op, uint32_t w, const uint32_t *const *a, const uint32_t *wa, uint32_t i0, uint32_t *d, uint32_t *lavoro);
int fnx_ricalcola(fnxrt *rt, struct lista *leggi, struct lista *scrivi);
#endif
