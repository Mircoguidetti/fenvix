/* Strict JSON reader: repeated keys, NaN, leading zeros, broken UTF-8 and anything after the document are errors. */
#ifndef FNX_JSON_H
#define FNX_JSON_H
#include <stddef.h>
#include <stdint.h>

enum { J_NULL, J_FALSE, J_TRUE, J_INTEGER, J_BIG, J_REAL, J_TEXT, J_LIST, J_OBJECT };

/* The nodes are in text order: the first child of `i` is i + 1. Node 0 is the root, so 0 also means "none". */
struct jnode {
  union {
    int64_t i;                  /* J_INTEGER: fits in 64 bits */
    size_t text;                /* J_TEXT: the final zero is there. J_BIG, J_REAL: `n` characters, without it */
  } v;
  uint32_t next;                /* following sibling */
  uint32_t n;                   /* children, or characters */
  size_t key;                   /* inside an object: place of the name in the text */
  uint8_t type;
};
struct fnx_json {
  char *t;                      /* the text, changed in place; it belongs to whoever gave it */
  struct jnode *x;
  size_t n, cap;
};

/* Of the `n` bytes of `t` it writes only inside. Returns 0, 1 if the text is wrong (with err), 2 if memory is short. Always to be freed */
int fnx_json_parse(struct fnx_json *d, char *t, size_t n, char *err, size_t nerr);
void fnx_json_free(struct fnx_json *d);
uint32_t fnx_json_child(const struct fnx_json *d, uint32_t i);                         /* the first one, 0 if there is none */
uint32_t fnx_json_find(const struct fnx_json *d, uint32_t object, const char *key); /* 0 if it is not there or it is not an object */
#endif
