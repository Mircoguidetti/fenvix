/* Lettore JSON stretto: chiavi ripetute, NaN, zeri davanti, UTF-8 rotto e coda dopo il documento sono errori. */
#ifndef FNX_JSON_H
#define FNX_JSON_H
#include <stddef.h>
#include <stdint.h>

enum { J_NULLA, J_FALSO, J_VERO, J_INTERO, J_GRANDE, J_REALE, J_TESTO, J_LISTA, J_OGGETTO };

/* I nodi stanno nell'ordine del testo: il primo figlio di `i` è i + 1. Il nodo 0 è la radice, quindi 0 vuol dire anche "nessuno". */
struct jnodo {
  union {
    int64_t i;                  /* J_INTERO: sta in 64 bit */
    size_t testo;               /* J_TESTO: lo zero finale c'è. J_GRANDE, J_REALE: `n` caratteri, senza */
  } v;
  uint32_t segue;               /* fratello dopo */
  uint32_t n;                   /* figli, o caratteri */
  size_t chiave;                /* dentro un oggetto: posto del nome nel testo */
  uint8_t tipo;
};
struct fnx_json {
  char *t;                      /* il testo, cambiato sul posto; è di chi lo ha dato */
  struct jnodo *x;
  size_t n, cap;
};

/* Dei `n` byte di `t` si scrive solo dentro. Torna 0, 1 se il testo è sbagliato (con err), 2 se manca la memoria. Va liberato sempre */
int fnx_json_leggi(struct fnx_json *d, char *t, size_t n, char *err, size_t nerr);
void fnx_json_libera(struct fnx_json *d);
uint32_t fnx_json_figlio(const struct fnx_json *d, uint32_t i);                        /* il primo, 0 se non ce n'è */
uint32_t fnx_json_cerca(const struct fnx_json *d, uint32_t oggetto, const char *chiave); /* 0 se non c'è o non è un oggetto */
#endif
