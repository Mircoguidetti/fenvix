#include "json.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_NESTING 100

struct reader {
  struct fnx_json *d;
  size_t n, p;                  /* reads only before n */
  char *err;
  size_t nerr;
  int outcome;
};

static int fail(struct reader *l, const char *what) {
  if (!l->outcome) {
    l->outcome = 1;
    snprintf(l->err, l->nerr, "JSON, byte %zu: %s", l->p, what);
  }
  return 0;
}
static int out_of_memory(struct reader *l) { l->outcome = 2; return 0; }

static void skip_spaces(struct reader *l) {
  while (l->p < l->n && memchr(" \t\r\n", l->d->t[l->p], 4)) l->p++;
}

/* a new node; 0 if not possible (the root is a special case: it returns 0 too, and one looks at l->outcome) */
static uint32_t new_node(struct reader *l, int type) {
  struct fnx_json *d = l->d;
  if (d->n >= UINT32_MAX) return (uint32_t)fail(l, "document too big");
  if (d->n == d->cap) {
    size_t cap = d->cap ? 2 * d->cap : 256;
    struct jnode *x = realloc(d->x, cap * sizeof *x);
    if (!x) return (uint32_t)out_of_memory(l);
    d->x = x;
    d->cap = cap;
  }
  memset(&d->x[d->n], 0, sizeof *d->x);
  d->x[d->n].type = (uint8_t)type;
  return (uint32_t)d->n++;
}

static int hex4(struct reader *l, unsigned *v) {
  *v = 0;
  for (int i = 0; i < 4; i++, l->p++) {
    char c = l->p < l->n ? l->d->t[l->p] : 0;
    int x = c >= '0' && c <= '9' ? c - '0' : c >= 'a' && c <= 'f' ? c - 'a' + 10 : c >= 'A' && c <= 'F' ? c - 'A' + 10 : -1;
    if (x < 0) return fail(l, "\\u without four digits");
    *v = *v << 4 | (unsigned)x;
  }
  return 1;
}

/* bytes of a correct UTF-8 character at p, 0 if it is broken (overlong forms, surrogates and beyond U+10FFFF included) */
static int utf8(const unsigned char *p, size_t left) {
  unsigned c = p[0], v;
  int n = c < 0x80 ? 1 : c >= 0xc2 && c < 0xe0 ? 2 : c >= 0xe0 && c < 0xf0 ? 3 : c >= 0xf0 && c < 0xf5 ? 4 : 0;
  if (!n || (size_t)n > left) return 0;
  v = c & (0x7fu >> n);
  for (int i = 1; i < n; i++) {
    if ((p[i] & 0xc0) != 0x80) return 0;
    v = v << 6 | (p[i] & 0x3fu);
  }
  if ((n == 3 && v < 0x800) || (n == 4 && (v < 0x10000 || v > 0x10ffff)) || (v >= 0xd800 && v < 0xe000)) return 0;
  return n;
}

/* reads a quoted text and rewrites it in place with the final zero: the result is never longer */
static int text(struct reader *l, size_t *where, size_t *count) {
  char *t = l->d->t;
  size_t q;
  if (l->p >= l->n || t[l->p] != '"') return fail(l, "a quoted text is needed");
  q = *where = ++l->p;
  for (;;) {
    unsigned char c;
    if (l->p >= l->n) return fail(l, "text without an end");
    c = (unsigned char)t[l->p];
    if (c == '"') break;
    if (c < 0x20) return fail(l, "control character in a text");
    if (c == '\\') {
      static const char from[] = "\"\\/bfnrt", a[] = "\"\\/\b\f\n\r\t";
      const char *z;
      unsigned v, w;
      c = ++l->p < l->n ? (unsigned char)t[l->p] : 0;
      l->p++;
      if (c == 'u') {
        if (!hex4(l, &v)) return 0;
        if (v >= 0xd800 && v < 0xe000) {
          if (v >= 0xdc00 || l->p + 1 >= l->n || t[l->p] != '\\' || t[l->p + 1] != 'u') return fail(l, "half a character");
          l->p += 2;
          if (!hex4(l, &w)) return 0;
          if (w < 0xdc00 || w >= 0xe000) return fail(l, "half a character");
          v = 0x10000 + ((v - 0xd800) << 10) + (w - 0xdc00);
        }
        if (!v) return fail(l, "zero character in a text");
        if (v < 0x80) t[q++] = (char)v;
        else {
          int n = v < 0x800 ? 2 : v < 0x10000 ? 3 : 4;
          t[q++] = (char)((0xf00 >> n & 0xff) | v >> 6 * (n - 1));
          for (int i = n - 2; i >= 0; i--) t[q++] = (char)(0x80 | (v >> 6 * i & 0x3f));
        }
      } else if (c && (z = strchr(from, c))) t[q++] = a[z - from];
      else return fail(l, "\\ followed by a wrong character");
    } else {
      int n = utf8((const unsigned char *)t + l->p, l->n - l->p);
      if (!n) return fail(l, "broken UTF-8");
      memmove(t + q, t + l->p, (size_t)n);
      q += (size_t)n;
      l->p += (size_t)n;
    }
  }
  l->p++;
  t[q] = 0;
  *count = q - *where;
  return 1;
}

static int digit(const struct reader *l) { return l->p < l->n && l->d->t[l->p] >= '0' && l->d->t[l->p] <= '9'; }

static int number(struct reader *l) {
  const char *t = l->d->t;
  size_t p0 = l->p, first;
  int minus = t[l->p] == '-', real = 0, big = 0;
  uint64_t v = 0;
  uint32_t i;
  l->p += (size_t)minus;
  first = l->p;
  if (!digit(l)) return fail(l, "unknown value");
  for (; digit(l); l->p++) {
    unsigned c = (unsigned)(t[l->p] - '0');
    if (v > ((uint64_t)INT64_MAX - c) / 10) big = 1;
    else v = 10 * v + c;
  }
  if (t[first] == '0' && l->p > first + 1) return fail(l, "number with a leading zero");
  if (l->p < l->n && t[l->p] == '.') {
    real = 1;
    l->p++;
    if (!digit(l)) return fail(l, "broken number");
    while (digit(l)) l->p++;
  }
  if (l->p < l->n && (t[l->p] == 'e' || t[l->p] == 'E')) {
    real = 1;
    l->p++;
    if (l->p < l->n && (t[l->p] == '+' || t[l->p] == '-')) l->p++;
    if (!digit(l)) return fail(l, "broken number");
    while (digit(l)) l->p++;
  }
  if (l->p - p0 > UINT32_MAX) return fail(l, "number too long");
  i = new_node(l, real ? J_REAL : big ? J_BIG : J_INTEGER);
  if (l->outcome) return 0;
  if (real || big) {
    l->d->x[i].v.text = p0;
    l->d->x[i].n = (uint32_t)(l->p - p0);
  } else l->d->x[i].v.i = minus ? -(int64_t)v : (int64_t)v;
  return 1;
}

static uint64_t hash_key(const char *s) {
  uint64_t h = 1469598103934665603u;
  for (; *s; s++) h = (h ^ (unsigned char)*s) * 1099511628211u;
  return h ^ h >> 32;
}

/* no key twice in object i */
static int unique_keys(struct reader *l, uint32_t i) {
  const struct jnode *x = l->d->x;
  const char *t = l->d->t;
  uint32_t n = x[i].n, k = n ? i + 1 : 0, *tab;
  size_t m = 16;
  if (n < 2) return 1;
  while (m < 2 * (size_t)n) m *= 2;
  if (!(tab = calloc(m, sizeof *tab))) return out_of_memory(l);
  for (; k; k = x[k].next) {
    size_t h = hash_key(t + x[k].key) & (m - 1);
    for (; tab[h]; h = (h + 1) & (m - 1))
      if (!strcmp(t + x[tab[h]].key, t + x[k].key)) {
        fail(l, "repeated key");
        snprintf(l->err, l->nerr, "JSON: repeated key \"%.200s\"", t + x[k].key);
        free(tab);
        return 0;
      }
    tab[h] = k;
  }
  free(tab);
  return 1;
}

static int value(struct reader *l, int nesting) {
  static const struct { const char *s; int type; } words[] = {{"null", J_NULL}, {"false", J_FALSE}, {"true", J_TRUE}};
  const char *t = l->d->t;
  uint32_t i, before = 0, n = 0;
  char c;
  skip_spaces(l);
  if (l->p >= l->n) return fail(l, "a value is missing");
  c = t[l->p];
  if (c == '"') {
    size_t where, count;
    if (!text(l, &where, &count)) return 0;
    if (count > UINT32_MAX) return fail(l, "text too long");
    i = new_node(l, J_TEXT);
    if (l->outcome) return 0;
    l->d->x[i].v.text = where;
    l->d->x[i].n = (uint32_t)count;
    return 1;
  }
  if (c != '[' && c != '{') {
    for (size_t k = 0; k < 3; k++) {
      size_t m = strlen(words[k].s);
      if (l->n - l->p >= m && !memcmp(t + l->p, words[k].s, m)) {
        l->p += m;
        new_node(l, words[k].type);
        return !l->outcome;
      }
    }
    return number(l);
  }
  if (nesting == MAX_NESTING) return fail(l, "too many levels");
  i = new_node(l, c == '[' ? J_LIST : J_OBJECT);
  if (l->outcome) return 0;
  l->p++;
  skip_spaces(l);
  if (l->p < l->n && t[l->p] == (c == '[' ? ']' : '}')) {
    l->p++;
    return 1;
  }
  for (;;) {
    size_t key = 0, count;
    uint32_t self;
    if (c == '{') {
      skip_spaces(l);
      if (!text(l, &key, &count)) return 0;
      skip_spaces(l);
      if (l->p >= l->n || t[l->p] != ':') return fail(l, "the colon is missing");
      l->p++;
    }
    self = (uint32_t)l->d->n;
    if (!value(l, nesting + 1)) return 0;
    l->d->x[self].key = key;
    if (before) l->d->x[before].next = self;
    before = self;
    n++;
    skip_spaces(l);
    if (l->p < l->n && t[l->p] == ',') l->p++;
    else break;
  }
  if (l->p >= l->n || t[l->p] != (c == '[' ? ']' : '}')) return fail(l, "list or object without an end");
  l->p++;
  l->d->x[i].n = n;
  return c == '[' || unique_keys(l, i);
}

int fnx_json_parse(struct fnx_json *d, char *t, size_t n, char *err, size_t nerr) {
  struct reader l = {d, n, 0, err, nerr, 0};
  memset(d, 0, sizeof *d);
  d->t = t;
  if (value(&l, 0)) {
    skip_spaces(&l);
    if (l.p != n) fail(&l, "more text after the end");
  }
  return l.outcome;
}

void fnx_json_free(struct fnx_json *d) {
  free(d->x);
  memset(d, 0, sizeof *d);
}

uint32_t fnx_json_child(const struct fnx_json *d, uint32_t i) {
  return (d->x[i].type == J_LIST || d->x[i].type == J_OBJECT) && d->x[i].n ? i + 1 : 0;
}

uint32_t fnx_json_find(const struct fnx_json *d, uint32_t object, const char *key) {
  if (d->x[object].type != J_OBJECT) return 0;
  for (uint32_t k = fnx_json_child(d, object); k; k = d->x[k].next)
    if (!strcmp(d->t + d->x[k].key, key)) return k;
  return 0;
}
