#include "json.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define PROFONDO 100

struct lettore {
  struct fnx_json *d;
  size_t n, p;                  /* si legge solo prima di n */
  char *err;
  size_t nerr;
  int esito;
};

static int sbaglia(struct lettore *l, const char *che) {
  if (!l->esito) {
    l->esito = 1;
    snprintf(l->err, l->nerr, "JSON, byte %zu: %s", l->p, che);
  }
  return 0;
}
static int finita(struct lettore *l) { l->esito = 2; return 0; }

static void spazi(struct lettore *l) {
  while (l->p < l->n && memchr(" \t\r\n", l->d->t[l->p], 4)) l->p++;
}

/* un nodo nuovo; 0 se non si può (la radice è un caso a parte: torna 0 anche lei, e si guarda l->esito) */
static uint32_t nuovo(struct lettore *l, int tipo) {
  struct fnx_json *d = l->d;
  if (d->n >= UINT32_MAX) return (uint32_t)sbaglia(l, "documento troppo grande");
  if (d->n == d->cap) {
    size_t cap = d->cap ? 2 * d->cap : 256;
    struct jnodo *x = realloc(d->x, cap * sizeof *x);
    if (!x) return (uint32_t)finita(l);
    d->x = x;
    d->cap = cap;
  }
  memset(&d->x[d->n], 0, sizeof *d->x);
  d->x[d->n].tipo = (uint8_t)tipo;
  return (uint32_t)d->n++;
}

static int esa4(struct lettore *l, unsigned *v) {
  *v = 0;
  for (int i = 0; i < 4; i++, l->p++) {
    char c = l->p < l->n ? l->d->t[l->p] : 0;
    int x = c >= '0' && c <= '9' ? c - '0' : c >= 'a' && c <= 'f' ? c - 'a' + 10 : c >= 'A' && c <= 'F' ? c - 'A' + 10 : -1;
    if (x < 0) return sbaglia(l, "\\u senza quattro cifre");
    *v = *v << 4 | (unsigned)x;
  }
  return 1;
}

/* byte di un carattere UTF-8 giusto in p, 0 se è rotto (forme troppo lunghe, surrogati e oltre U+10FFFF compresi) */
static int utf8(const unsigned char *p, size_t resta) {
  unsigned c = p[0], v;
  int n = c < 0x80 ? 1 : c >= 0xc2 && c < 0xe0 ? 2 : c >= 0xe0 && c < 0xf0 ? 3 : c >= 0xf0 && c < 0xf5 ? 4 : 0;
  if (!n || (size_t)n > resta) return 0;
  v = c & (0x7fu >> n);
  for (int i = 1; i < n; i++) {
    if ((p[i] & 0xc0) != 0x80) return 0;
    v = v << 6 | (p[i] & 0x3fu);
  }
  if ((n == 3 && v < 0x800) || (n == 4 && (v < 0x10000 || v > 0x10ffff)) || (v >= 0xd800 && v < 0xe000)) return 0;
  return n;
}

/* legge un testo fra virgolette e lo riscrive sul posto con lo zero finale: il risultato non è mai più lungo */
static int testo(struct lettore *l, size_t *dove, size_t *quanti) {
  char *t = l->d->t;
  size_t q;
  if (l->p >= l->n || t[l->p] != '"') return sbaglia(l, "serve un testo fra virgolette");
  q = *dove = ++l->p;
  for (;;) {
    unsigned char c;
    if (l->p >= l->n) return sbaglia(l, "testo senza fine");
    c = (unsigned char)t[l->p];
    if (c == '"') break;
    if (c < 0x20) return sbaglia(l, "carattere di controllo in un testo");
    if (c == '\\') {
      static const char da[] = "\"\\/bfnrt", a[] = "\"\\/\b\f\n\r\t";
      const char *z;
      unsigned v, w;
      c = ++l->p < l->n ? (unsigned char)t[l->p] : 0;
      l->p++;
      if (c == 'u') {
        if (!esa4(l, &v)) return 0;
        if (v >= 0xd800 && v < 0xe000) {
          if (v >= 0xdc00 || l->p + 1 >= l->n || t[l->p] != '\\' || t[l->p + 1] != 'u') return sbaglia(l, "mezzo carattere");
          l->p += 2;
          if (!esa4(l, &w)) return 0;
          if (w < 0xdc00 || w >= 0xe000) return sbaglia(l, "mezzo carattere");
          v = 0x10000 + ((v - 0xd800) << 10) + (w - 0xdc00);
        }
        if (!v) return sbaglia(l, "carattere zero in un testo");
        if (v < 0x80) t[q++] = (char)v;
        else {
          int n = v < 0x800 ? 2 : v < 0x10000 ? 3 : 4;
          t[q++] = (char)((0xf00 >> n & 0xff) | v >> 6 * (n - 1));
          for (int i = n - 2; i >= 0; i--) t[q++] = (char)(0x80 | (v >> 6 * i & 0x3f));
        }
      } else if (c && (z = strchr(da, c))) t[q++] = a[z - da];
      else return sbaglia(l, "\\ seguito da un carattere sbagliato");
    } else {
      int n = utf8((const unsigned char *)t + l->p, l->n - l->p);
      if (!n) return sbaglia(l, "UTF-8 rotto");
      memmove(t + q, t + l->p, (size_t)n);
      q += (size_t)n;
      l->p += (size_t)n;
    }
  }
  l->p++;
  t[q] = 0;
  *quanti = q - *dove;
  return 1;
}

static int cifra(const struct lettore *l) { return l->p < l->n && l->d->t[l->p] >= '0' && l->d->t[l->p] <= '9'; }

static int numero(struct lettore *l) {
  const char *t = l->d->t;
  size_t p0 = l->p, primo;
  int meno = t[l->p] == '-', reale = 0, grande = 0;
  uint64_t v = 0;
  uint32_t i;
  l->p += (size_t)meno;
  primo = l->p;
  if (!cifra(l)) return sbaglia(l, "valore sconosciuto");
  for (; cifra(l); l->p++) {
    unsigned c = (unsigned)(t[l->p] - '0');
    if (v > ((uint64_t)INT64_MAX - c) / 10) grande = 1;
    else v = 10 * v + c;
  }
  if (t[primo] == '0' && l->p > primo + 1) return sbaglia(l, "numero con uno zero davanti");
  if (l->p < l->n && t[l->p] == '.') {
    reale = 1;
    l->p++;
    if (!cifra(l)) return sbaglia(l, "numero rotto");
    while (cifra(l)) l->p++;
  }
  if (l->p < l->n && (t[l->p] == 'e' || t[l->p] == 'E')) {
    reale = 1;
    l->p++;
    if (l->p < l->n && (t[l->p] == '+' || t[l->p] == '-')) l->p++;
    if (!cifra(l)) return sbaglia(l, "numero rotto");
    while (cifra(l)) l->p++;
  }
  if (l->p - p0 > UINT32_MAX) return sbaglia(l, "numero troppo lungo");
  i = nuovo(l, reale ? J_REALE : grande ? J_GRANDE : J_INTERO);
  if (l->esito) return 0;
  if (reale || grande) {
    l->d->x[i].v.testo = p0;
    l->d->x[i].n = (uint32_t)(l->p - p0);
  } else l->d->x[i].v.i = meno ? -(int64_t)v : (int64_t)v;
  return 1;
}

static uint64_t mescola(const char *s) {
  uint64_t h = 1469598103934665603u;
  for (; *s; s++) h = (h ^ (unsigned char)*s) * 1099511628211u;
  return h ^ h >> 32;
}

/* nessuna chiave due volte nell'oggetto i */
static int chiavi(struct lettore *l, uint32_t i) {
  const struct jnodo *x = l->d->x;
  const char *t = l->d->t;
  uint32_t n = x[i].n, k = n ? i + 1 : 0, *tab;
  size_t m = 16;
  if (n < 2) return 1;
  while (m < 2 * (size_t)n) m *= 2;
  if (!(tab = calloc(m, sizeof *tab))) return finita(l);
  for (; k; k = x[k].segue) {
    size_t h = mescola(t + x[k].chiave) & (m - 1);
    for (; tab[h]; h = (h + 1) & (m - 1))
      if (!strcmp(t + x[tab[h]].chiave, t + x[k].chiave)) {
        sbaglia(l, "chiave ripetuta");
        snprintf(l->err, l->nerr, "JSON: chiave ripetuta \"%.200s\"", t + x[k].chiave);
        free(tab);
        return 0;
      }
    tab[h] = k;
  }
  free(tab);
  return 1;
}

static int valore(struct lettore *l, int fondo) {
  static const struct { const char *s; int tipo; } parole[] = {{"null", J_NULLA}, {"false", J_FALSO}, {"true", J_VERO}};
  const char *t = l->d->t;
  uint32_t i, prima = 0, n = 0;
  char c;
  spazi(l);
  if (l->p >= l->n) return sbaglia(l, "manca un valore");
  c = t[l->p];
  if (c == '"') {
    size_t dove, quanti;
    if (!testo(l, &dove, &quanti)) return 0;
    if (quanti > UINT32_MAX) return sbaglia(l, "testo troppo lungo");
    i = nuovo(l, J_TESTO);
    if (l->esito) return 0;
    l->d->x[i].v.testo = dove;
    l->d->x[i].n = (uint32_t)quanti;
    return 1;
  }
  if (c != '[' && c != '{') {
    for (size_t k = 0; k < 3; k++) {
      size_t m = strlen(parole[k].s);
      if (l->n - l->p >= m && !memcmp(t + l->p, parole[k].s, m)) {
        l->p += m;
        nuovo(l, parole[k].tipo);
        return !l->esito;
      }
    }
    return numero(l);
  }
  if (fondo == PROFONDO) return sbaglia(l, "troppi livelli");
  i = nuovo(l, c == '[' ? J_LISTA : J_OGGETTO);
  if (l->esito) return 0;
  l->p++;
  spazi(l);
  if (l->p < l->n && t[l->p] == (c == '[' ? ']' : '}')) {
    l->p++;
    return 1;
  }
  for (;;) {
    size_t chiave = 0, quanti;
    uint32_t io;
    if (c == '{') {
      spazi(l);
      if (!testo(l, &chiave, &quanti)) return 0;
      spazi(l);
      if (l->p >= l->n || t[l->p] != ':') return sbaglia(l, "mancano i due punti");
      l->p++;
    }
    io = (uint32_t)l->d->n;
    if (!valore(l, fondo + 1)) return 0;
    l->d->x[io].chiave = chiave;
    if (prima) l->d->x[prima].segue = io;
    prima = io;
    n++;
    spazi(l);
    if (l->p < l->n && t[l->p] == ',') l->p++;
    else break;
  }
  if (l->p >= l->n || t[l->p] != (c == '[' ? ']' : '}')) return sbaglia(l, "lista o oggetto senza fine");
  l->p++;
  l->d->x[i].n = n;
  return c == '[' || chiavi(l, i);
}

int fnx_json_leggi(struct fnx_json *d, char *t, size_t n, char *err, size_t nerr) {
  struct lettore l = {d, n, 0, err, nerr, 0};
  memset(d, 0, sizeof *d);
  d->t = t;
  if (valore(&l, 0)) {
    spazi(&l);
    if (l.p != n) sbaglia(&l, "altro testo dopo la fine");
  }
  return l.esito;
}

void fnx_json_libera(struct fnx_json *d) {
  free(d->x);
  memset(d, 0, sizeof *d);
}

uint32_t fnx_json_figlio(const struct fnx_json *d, uint32_t i) {
  return (d->x[i].tipo == J_LISTA || d->x[i].tipo == J_OGGETTO) && d->x[i].n ? i + 1 : 0;
}

uint32_t fnx_json_cerca(const struct fnx_json *d, uint32_t oggetto, const char *chiave) {
  if (d->x[oggetto].tipo != J_OGGETTO) return 0;
  for (uint32_t k = fnx_json_figlio(d, oggetto); k; k = d->x[k].segue)
    if (!strcmp(d->t + d->x[k].chiave, chiave)) return k;
  return 0;
}
