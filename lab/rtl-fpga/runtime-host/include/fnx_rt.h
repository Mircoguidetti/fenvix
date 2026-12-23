/* Nucleo del programma dell'host (docs/rtl-fpga/runtime-host/PROGETTO-runtime.md): legge un programma ISA v4 (V = 1), legge e scrive
 * lo stato per nome, fa e rimette fotografie, fa correre la macchina con un banco di prova.
 *
 * Ogni funzione che torna `int` dà FNXRT_OK (0) o un codice di errore; il testo lo dà fnxrt_errore. Niente si stampa.
 * Una libreria aperta si usa da un thread alla volta; più librerie aperte insieme non si vedono.
 *
 * Valori: parole da 32 bit, la prima è la più bassa, (larghezza + 31) / 32 parole. Un bit acceso sopra la larghezza è un errore.
 *
 * Condizioni:
 *   da caricare   dopo l'apertura e dopo un errore della strada o della macchina: serve fnxrt_carica
 *   buona         si può fare tutto
 *   da rimettere  dopo un errore del banco a macchina partita: serve fnxrt_carica o fnxrt_ripristina
 * Le funzioni segnate [B] vogliono la condizione buona, se no tornano FNXRT_ESTATO e non cambiano niente. */
#ifndef FNX_RT_H
#define FNX_RT_H
#include <stddef.h>
#include <stdint.h>
#include "fnx_strada.h"
#ifdef __cplusplus
extern "C" {
#endif

enum {
  FNXRT_OK = 0,
  FNXRT_EARGOMENTI,             /* chi chiama ha dato qualcosa di sbagliato; non è cambiato niente */
  FNXRT_EPROGRAMMA,             /* il programma viola il contratto */
  FNXRT_ENONADATTO,             /* il programma è valido, ma questa libreria o questa macchina non lo reggono */
  FNXRT_ESTATO,                 /* adesso non si può; non è cambiato niente */
  FNXRT_ESTRADA,                /* una funzione della strada è fallita o non ha rispettato le sue regole */
  FNXRT_ETEMPO,                 /* la macchina non si muove più (lo dice la strada) */
  FNXRT_EMACCHINA,              /* la macchina segnala un errore o dà un valore impossibile */
  FNXRT_EBANCO,                 /* una funzione del banco ha dato errore, o un ingresso troppo largo */
  FNXRT_EFILE,                  /* file che non si legge o non si scrive, rovinato, o fotografia di un altro programma */
  FNXRT_EMEMORIA                /* memoria dell'host finita */
};

typedef struct fnxrt fnxrt;

/* ---- programma ---- */
/* legge PROGRAMMA.fnxp.json e PROGRAMMA.fnxp.bin (ISA v4 §8); `strada` si copia. Dopo un errore *rt c'è lo stesso, solo per leggere il
 * testo, e va chiuso; è NULL solo se manca la memoria anche per quello. */
int fnxrt_apri(fnxrt **rt, const char *programma, const fnx_strada *strada);
/* da dentro una funzione del banco non fa niente */
void fnxrt_chiudi(fnxrt *rt);
/* il testo dell'ultimo errore, "" se non ce ne sono stati */
const char *fnxrt_errore(const fnxrt *rt);
/* quello che non è un errore ma va detto, una riga ciascuno; "" se non c'è niente */
const char *fnxrt_avvisi(const fnxrt *rt);
/* carica tutto e riparte dal ciclo 0. Svuota la coda dei gruppi e dimentica gli ingressi fermi */
int fnxrt_carica(fnxrt *rt);
/* cicli del chip fatti finora, cioè il numero del prossimo. Ha senso solo in condizione buona e fuori da una corsa */
uint64_t fnxrt_ciclo(const fnxrt *rt);

enum { FNXRT_PEZZO = 0 };       /* cicli al più in una corsa sola della macchina, da 1 a 2^32 - 1. Di serie: 65.536 se il banco ha una
                                 * funzione, 2^32 - 1 se no; impostato, vale per tutti e due */
int fnxrt_imposta(fnxrt *rt, int che, uint64_t valore);

/* ---- nomi: si possono usare in ogni condizione, e dal banco ---- */
enum { FNXRT_STATO = 0, FNXRT_INGRESSO = 1, FNXRT_USCITA = 2 };                    /* classi: ognuna ha i suoi nomi */
enum { FNXRT_REGISTRO, FNXRT_PARTE, FNXRT_MEMORIA, FNXRT_PORTA_IN, FNXRT_PORTA_OUT };
#define FNXRT_NESSUN_POSTO ((size_t)-1)
typedef struct {
  const char *nome;             /* vale fino alla chiusura */
  int classe, tipo;             /* FNXRT_PARTE: un registro del chip che sta dentro un altro (`pacchi` di ISA §8) */
  uint32_t larghezza;           /* bit di un valore */
  uint32_t profondita;          /* voci di una memoria; 1 per gli altri */
  size_t posto;                 /* ingressi e uscite: prima parola nei dati del banco. FNXRT_NESSUN_POSTO per gli altri e per un'uscita
                                 * che durante una corsa non arriva: si legge solo da fermo */
  int derivato;                 /* 1: registro aggiunto dal compilatore: si ricalcola da solo e non si deposita. Anche per una sua parte */
} fnxrt_info_t;
int fnxrt_quanti(const fnxrt *rt);                                                 /* i numeri vanno da 0 a quanti - 1 */
int fnxrt_cerca(const fnxrt *rt, int classe, const char *nome);                    /* -1 se non c'è */
int fnxrt_info(const fnxrt *rt, int h, fnxrt_info_t *i);                           /* un numero sbagliato non lascia un testo */
int fnxrt_condizione(const fnxrt *rt, const char *nome);                           /* bit della maschera, -1 se non c'è */
size_t fnxrt_parole_ingressi(const fnxrt *rt);                                     /* quante parole hanno i dati del banco */
size_t fnxrt_parole_uscite(const fnxrt *rt);

/* ---- stato, a motore fermo ---- */
/* [B] registri, parti, memorie (`n` voci da `voce`) e uscite dell'ultimo ciclo fatto (a ciclo 0 non ci sono: FNXRT_ESTATO). Per quello che
 * non è una memoria voce = 0 e n = 1 */
int fnxrt_leggi(fnxrt *rt, int h, uint32_t voce, uint32_t n, uint32_t *val);
typedef struct { int h; uint32_t voce, n; const uint32_t *val; } fnxrt_dep;
/* [B] scrive registri, parti e voci di memoria, nell'ordine, poi ricalcola i registri derivati. Prima controlla tutto */
int fnxrt_deposita(fnxrt *rt, const fnxrt_dep *d, size_t n);

/* ---- corsa ---- */
/* [B] valore di un ingresso per le corse a ingressi fermi. Resta fino a un caricamento, un ripristino o una corsa a flusso o reattiva */
int fnxrt_ingresso(fnxrt *rt, int h, const uint32_t *val);

/* Le funzioni del banco tornano 0, o un numero diverso se c'è un errore. Dentro, della libreria possono usare solo i nomi. */
typedef struct {
  void *x;
  /* dà gli ingressi del ciclo k, tutti; `val` arriva a 0. Si chiama una volta per ciclo, in ordine, anche per cicli che la corsa poi non
   * fa: quei gruppi restano in coda per la corsa dopo. NULL: ingressi fermi */
  int (*ingressi)(void *x, uint64_t k, uint32_t *val);
  /* riceve le uscite del ciclo k. Si chiama una volta per ciclo fatto, in ordine. Può essere NULL */
  int (*uscite)(void *x, uint64_t k, const uint32_t *val);
  int reattivo;                 /* 1: ingressi(k) si chiama solo dopo uscite(k - 1) */
} fnxrt_banco;
typedef struct {
  uint64_t fatti;               /* cicli fatti da questa chiamata; con un errore del banco, quelli buoni */
  int fermata;                  /* 1: si è fermata per la maschera */
  int parola;                   /* condizioni vere nell'ultimo di quei cicli; -1 se il programma non ne ha o se fatti = 0 */
} fnxrt_esito;
/* [B] n cicli, o meno se una condizione della maschera è vera: allora l'ultimo ciclo fatto è quello in cui era vera. `banco` NULL: ingressi
 * fermi e nessuna uscita consegnata. `esito` può essere NULL.
 * Errore del banco al ciclo k (FNXRT_EBANCO): conta solo se la macchina arriva a k. Se k è il primo ciclo di una corsa o di un pezzo la
 * macchina non parte e la condizione resta buona: riprovando, k si chiede di nuovo. Se no la condizione è "da rimettere". Un errore delle
 * uscite la fa diventare "da rimettere" sempre. Le regole intere: PROGETTO-runtime.md §3. */
int fnxrt_corri(fnxrt *rt, uint64_t n, uint16_t maschera, const fnxrt_banco *banco, fnxrt_esito *esito);
size_t fnxrt_gruppi_in_coda(const fnxrt *rt);                                      /* un errore del banco in coda conta 1 */
int fnxrt_scarta_gruppi(fnxrt *rt);                                                /* [B] poi il banco riparte dal ciclo della macchina */

/* ---- fotografia ---- */
typedef struct fnxrt_foto fnxrt_foto;
/* [B] registri, uscite e memorie, numero del ciclo e gruppi in coda. Non ha gli ingressi fermi e la memoria del banco: quella la rimette chi
 * chiama, com'era al momento della fotografia */
int fnxrt_fotografa(fnxrt *rt, fnxrt_foto **foto);
int fnxrt_ripristina(fnxrt *rt, const fnxrt_foto *foto);                           /* in condizione buona o da rimettere */
uint64_t fnxrt_foto_ciclo(const fnxrt_foto *foto);
int fnxrt_foto_salva(fnxrt *rt, const fnxrt_foto *foto, const char *file);         /* in ogni condizione, ma non dal banco. Passa da `file`.tmp */
int fnxrt_foto_leggi(fnxrt *rt, const char *file, fnxrt_foto **foto);              /* come sopra */
void fnxrt_foto_libera(fnxrt_foto *foto);

#ifdef __cplusplus
}
#endif
#endif
