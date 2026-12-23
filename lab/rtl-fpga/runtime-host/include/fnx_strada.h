/* Quello che il nucleo del programma host chiede a chi parla con la macchina (docs/rtl-fpga/runtime-host/PROGETTO-runtime.md §4).
 * Una "strada" è una di queste strutture: la v4, la strada B, o la macchina finta delle prove.
 *
 * Le funzioni che tornano un codice danno 0 oppure un errore, e allora scrivono il loro testo in `err` (FNX_TESTO byte, zero finale compreso).
 * Gli errori: FNXRT_ENONADATTO, FNXRT_ESTRADA, FNXRT_ETEMPO, FNXRT_EMACCHINA, FNXRT_EMEMORIA (fnx_rt.h) e, solo da programma(),
 * FNXRT_EPROGRAMMA: il programma viola il contratto nella parte che controlla la strada. Un altro numero vale FNXRT_ESTRADA.
 * Dopo un errore di una funzione che tocca la macchina il nucleo vuole un caricamento.
 *
 * Indirizzi: la porta N1 di una FPGA, uguale nella fase 3 e nella v4: core << 20 | spazio << 18 | posto. */
#ifndef FNX_STRADA_H
#define FNX_STRADA_H
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

#define FNX_TESTO 256
#define FNX_NEL_GRUPPO 32768u   /* parole al più in una leggi() o in una scrivi() */
#define FNX_SP_REG 0u           /* registri: 17 bit, {C, V} */
#define FNX_SP_MEM 1u           /* memoria locale: parole da 16 bit */
#define FNX_INDIRIZZO(core, spazio, posto) ((uint32_t)(core) << 20 | (uint32_t)(spazio) << 18 | (uint32_t)(posto))

struct fnx_json;                /* il documento letto (src/json.h) */
typedef struct { uint32_t fpga, indirizzo; } fnx_posto;

/* Una corsa di N Vcycle, da j0. La strada chiama, fino alla fine:
 *   gruppo(n, k, val)          dà gli ingressi del ciclo k: prima di farlo, in ordine, una volta sola, k < j0 + N. In una corsa reattiva
 *                              solo dopo uscite(k - 1). In una corsa a ingressi fermi mai.
 *   uscite(n, k, val, parola)  consegna le uscite del ciclo k e la parola delle condizioni (0 se non ne ha): in ordine, una volta sola,
 *                              per OGNI ciclo fatto, anche se nessuna uscita arriva; val ha solo quelle che arrivano.
 * Se una delle due torna un numero diverso da 0 la strada ha rotto queste regole, e deve uscire con un errore.
 * val: per ogni ingresso, o uscita che arriva, nell'ordine del documento, (w + 31) / 32 parole, la più bassa per prima.
 * La corsa finisce dopo N cicli, o dopo il primo in cui parola & maschera non è 0. */
typedef struct {
  uint64_t j0;
  uint32_t N;
  uint16_t maschera;
  int fermi;                    /* 1: ingressi fermi, quelli dell'ultima ingressi_fermi() */
  int reattivo;
  void *n;
  int (*gruppo)(void *n, uint64_t k, uint32_t *val);
  int (*uscite)(void *n, uint64_t k, const uint32_t *val, uint32_t parola);
} fnx_corsa;

typedef struct {
  void *x;                      /* il primo argomento di tutte */
  /* all'apertura: il documento, già controllato dal nucleo per la sua parte, e le istruzioni. Valgono fino alla chiusura */
  int (*programma)(void *x, const struct fnx_json *doc, const uint64_t *istruzioni, size_t n, char *err);
  /* quello che la strada ha da dire senza che sia un errore, una riga ciascuno. Può mancare, o tornare NULL */
  const char *(*avvisi)(void *x);
  int (*carica)(void *x, char *err);                                               /* tutto; poi il ciclo è 0 */
  int (*leggi)(void *x, uint32_t fpga, uint32_t a, uint32_t *d, uint32_t n, char *err);   /* n parole di fila, a motore fermo */
  int (*scrivi)(void *x, uint32_t fpga, uint32_t a, const uint32_t *d, uint32_t n, char *err);
  int (*scrivi_ciclo)(void *x, uint64_t j, char *err);
  int (*ingressi_fermi)(void *x, const uint32_t *val, char *err);
  int (*corsa)(void *x, const fnx_corsa *c, uint32_t *fatti, char *err);

  /* tre domande sul posto delle cose; non toccano la macchina. Se mancano vale il caso semplice */
  /* il registro fisico di `r` nel ciclo k. Se manca: r */
  uint32_t (*posto)(void *x, uint32_t fpga, uint32_t core, uint32_t r, uint64_t k);
  /* i posti fuori dai registri che nel ciclo k hanno la parola q del registro numero `registro` (nell'ordine del documento): ne scrive al
   * più `max` in `out` e torna quanti sono. Se manca: nessuno */
  size_t (*fuori)(void *x, uint32_t registro, uint32_t q, uint64_t k, fnx_posto *out, size_t max);
  /* 1 se l'uscita numero `uscita` arriva durante la corsa. Se manca: tutte */
  int (*arriva)(void *x, uint32_t uscita);
} fnx_strada;

#ifdef __cplusplus
}
#endif
#endif
