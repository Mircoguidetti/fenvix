/* From a 64-bit word to an instruction, with the rules of ISA v4 §3 and §7. */
#include "internal.h"
#define V4_ISA_DATA
#include "isa_table.h"

_Static_assert(FIELDS == 16, "struct instr has room for 16 fields");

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
  for (uint32_t f = 0; f < FIELDS; f++)
    if (i->present >> f & 1 && (i->v[f] < isa_range[f][0] || i->v[f] > isa_range[f][1])) return "a field out of range";
  if (op == OP_SLICE && i->v[F_LO] + i->v[F_W] > 16) return "a SLICE that goes past bit 15";
  return 0;
}
