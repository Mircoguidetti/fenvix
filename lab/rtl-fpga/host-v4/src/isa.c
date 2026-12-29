/* From a word to an instruction, with the rules of ISA v4 §3 and §7, and of CORSIA-v4 §7 for the lane. */
#include "internal.h"
#define V4_ISA_DATA
#include "isa_table.h"

_Static_assert(FIELDS == 16, "struct instr has room for 16 fields");

static const char *ranges(const struct instr *i, const uint16_t range[FIELDS][2]) {
  for (uint32_t f = 0; f < FIELDS; f++)
    if (i->present >> f & 1 && (i->v[f] < range[f][0] || i->v[f] > range[f][1])) return "a field out of range";
  if (i->op == OP_SLICE && i->v[F_LO] + i->v[F_W] > 16) return "a SLICE that goes past bit 15";
  return 0;
}

const char *v4_decode(uint64_t word, struct instr *i) {
  uint32_t op = 0;
  while (op < OPS && (word & isa_ops[op].mask) != isa_ops[op].value) op++;
  if (op == OPS) return "there is no such instruction";
  *i = (struct instr){op, 0, {0}};
  if (word & ~isa_ops[op].used) return "bits set outside the fields";
  for (uint32_t k = 0; k < isa_ops[op].n; k++) {
    uint32_t f = isa_ops[op].piece[k].field, bits = isa_ops[op].piece[k].bits;
    i->v[f] = (uint16_t)((uint32_t)i->v[f] << bits | (uint32_t)(word >> isa_ops[op].piece[k].low & ((1u << bits) - 1)));
    i->present |= 1u << f;
  }
  return ranges(i, isa_range);
}

const char *v4_decode_lane(const uint64_t *word, struct instr *i) {
  const size_t all = sizeof lane_ops / sizeof *lane_ops;
  size_t n = 0;
  while (n < all && lane_ops[n].code != word[1] >> 3) n++;
  if (n == all) return "there is no such instruction in the lane";
  *i = (struct instr){lane_ops[n].op, 0, {0}};
  if (word[0] & ~lane_ops[n].used[0] || word[1] & ~lane_ops[n].used[1]) return "bits set outside the fields";
  for (uint32_t k = 0; k < lane_ops[n].n; k++) {
    const uint32_t f = lane_ops[n].piece[k].field, low = lane_ops[n].piece[k].low, bits = lane_ops[n].piece[k].bits;
    const uint64_t from = low >= 64 ? word[1] >> (low - 64) : low ? word[0] >> low | word[1] << (64 - low) : word[0];
    i->v[f] = (uint16_t)((uint32_t)i->v[f] << bits | (uint32_t)(from & ((1u << bits) - 1)));
    i->present |= 1u << f;
  }
  return ranges(i, lane_range);
}
