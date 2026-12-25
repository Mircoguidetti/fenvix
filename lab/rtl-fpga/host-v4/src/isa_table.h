/* Written by make_isa_table.py from docs/rtl-fpga/isa-v4/isa-v4.csv: do not change it by hand. */
enum { F_RD, F_A, F_B, F_C, F_D, F_K, F_LO, F_W, F_N, F_V, F_F, F_SLOT, F_BASE, F_CORE, F_U, F_PLACE, FIELDS };
enum { OP_NOP, OP_SET, OP_ADD, OP_ADDC, OP_SUB, OP_SUBB, OP_GETC, OP_MUL, OP_MULH, OP_AND, OP_OR, OP_XOR, OP_SHL, OP_SHR, OP_SRA, OP_FSHR, OP_SLICE, OP_SEQ, OP_SLTU, OP_SLTS, OP_MUX, OP_LLD, OP_LST, OP_SEND, OP_XSEND, OP_XRCV, OP_LUT, OPS };
#ifdef V4_ISA_DATA
/* smallest and largest value of a field */
static const uint16_t isa_range[FIELDS][2] = {
  [F_RD] = {0, 2047},
  [F_A] = {0, 2047},
  [F_B] = {0, 2047},
  [F_C] = {0, 2047},
  [F_D] = {0, 2047},
  [F_K] = {0, 15},
  [F_LO] = {0, 15},
  [F_W] = {1, 16},
  [F_N] = {1, 65535},
  [F_V] = {0, 65535},
  [F_F] = {0, 31},
  [F_SLOT] = {0, 65535},
  [F_BASE] = {0, 32767},
  [F_CORE] = {0, 2047},
  [F_U] = {0, 1},
  [F_PLACE] = {0, 2047},
};
/* pieces of a field, the high one first: {field, lowest bit, bits} */
static const struct isa_op isa_ops[OPS] = {
  [OP_NOP] = {"NOP", 0xf800000000000000u, 0x0000000000000000u, 0xf800ffff00000000u, 1, {{F_N, 32, 16}}},
  [OP_SET] = {"SET", 0xf800000000000000u, 0x0800000000000000u, 0xffffffff00000001u, 3, {{F_RD, 48, 11}, {F_V, 32, 16}, {F_U, 0, 1}}},
  [OP_ADD] = {"ADD", 0xf800000000000000u, 0x1000000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_ADDC] = {"ADDC", 0xf800000000000000u, 0x1800000000000000u, 0xffffffffffff8001u, 5, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_C, 15, 11}, {F_U, 0, 1}}},
  [OP_SUB] = {"SUB", 0xf800000000000000u, 0x2000000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_SUBB] = {"SUBB", 0xf800000000000000u, 0x2800000000000000u, 0xffffffffffff8001u, 5, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_C, 15, 11}, {F_U, 0, 1}}},
  [OP_GETC] = {"GETC", 0xf800000000000000u, 0x3000000000000000u, 0xffffffe000000001u, 3, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_U, 0, 1}}},
  [OP_MUL] = {"MUL", 0xf800000000000000u, 0x3800000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_MULH] = {"MULH", 0xf800000000000000u, 0x4000000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_AND] = {"AND", 0xf800000000000000u, 0x4800000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_OR] = {"OR", 0xf800000000000000u, 0x5000000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_XOR] = {"XOR", 0xf800000000000000u, 0x5800000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_SHL] = {"SHL", 0xf800000000000000u, 0x6000000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_K, 26, 11}, {F_U, 0, 1}}},
  [OP_SHR] = {"SHR", 0xf800000000000000u, 0x6800000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_K, 26, 11}, {F_U, 0, 1}}},
  [OP_SRA] = {"SRA", 0xf800000000000000u, 0x7000000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_K, 26, 11}, {F_U, 0, 1}}},
  [OP_FSHR] = {"FSHR", 0xf800000000000000u, 0x7800000000000000u, 0xffffffffffff8001u, 5, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_K, 15, 11}, {F_U, 0, 1}}},
  [OP_SLICE] = {"SLICE", 0xf800000000000000u, 0x8000000000000000u, 0xffffffffffff8001u, 5, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_LO, 26, 11}, {F_W, 15, 11}, {F_U, 0, 1}}},
  [OP_SEQ] = {"SEQ", 0xf800000000000000u, 0x8800000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_SLTU] = {"SLTU", 0xf800000000000000u, 0x9000000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_SLTS] = {"SLTS", 0xf800000000000000u, 0x9800000000000000u, 0xfffffffffc000001u, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_MUX] = {"MUX", 0xf800000000000000u, 0xa000000000000000u, 0xffffffffffff8001u, 5, {{F_RD, 48, 11}, {F_C, 15, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_U, 0, 1}}},
  [OP_LLD] = {"LLD", 0xf800000000000000u, 0xa800000000000000u, 0xffffffe00000ffffu, 4, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_BASE, 0, 15}, {F_U, 15, 1}}},
  [OP_LST] = {"LST", 0xf800000000000000u, 0xb000000000000000u, 0xf800ffffffffffffu, 4, {{F_A, 37, 11}, {F_BASE, 0, 15}, {F_B, 26, 11}, {F_C, 15, 11}}},
  [OP_SEND] = {"SEND", 0xf800000000000000u, 0xb800000000000000u, 0xfffffffffc000001u, 4, {{F_CORE, 26, 11}, {F_RD, 48, 11}, {F_A, 37, 11}, {F_U, 0, 1}}},
  [OP_XSEND] = {"XSEND", 0xf800000000000000u, 0xc000000000000000u, 0xf800ffffffe00001u, 3, {{F_SLOT, 21, 16}, {F_A, 37, 11}, {F_U, 0, 1}}},
  [OP_XRCV] = {"XRCV", 0xf800000000000000u, 0xc800000000000000u, 0xffffffe000000000u, 2, {{F_RD, 48, 11}, {F_PLACE, 37, 11}}},
  [OP_LUT] = {"LUT", 0xf000000000000000u, 0xf000000000000000u, 0xffffffffffffffffu, 7, {{F_RD, 48, 11}, {F_A, 37, 11}, {F_B, 26, 11}, {F_C, 15, 11}, {F_D, 4, 11}, {F_F, 59, 1}, {F_F, 0, 4}}},
};
#endif
