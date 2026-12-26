// The size of the machine that the synthesis builds, and the only place where it is written: fnx_cl_f2.sv takes its parameters from here.
// These are the values of the tests. On the AWS machine sulla_macchina.sh writes in their place the ones given to lancia.sh, which has no values
// of its own. One value for each line, nothing after it.
//   NX, NY      cores in each direction, 1 .. 255, at most 2,048 in all
//   W           words of 16 bits in the memory of a core: a power of 2, 1,024 .. 32,768
//   MEM_MASK    bit n = 1: core n has its memory (compilatore-v4: memory_mask.py)
//   XF          places in the queue of the XSENDs of a core: 256 or 512. The loader reads it from register 19
//   LANE        1: the machine has the lane (docs/rtl-fpga/lane-circuit/), 0: it has not. The loader reads it from register 21
//   L           stages of a core: cycles from the issue of an instruction to when its result can be read, 3 .. 14. The compiler must use the same number:
//               the loader reads it from register 18 and refuses a program made for another one
//   CAS_STYLE   where the mailbox of a core is: "block" (half a block RAM) or "distributed" (LUTs)
`define FNX4_NX 8
`define FNX4_NY 8
`define FNX4_W 16384
`define FNX4_MEM_MASK {2048{1'b1}}
`define FNX4_XF 512
`define FNX4_LANE 0
`define FNX4_CAS_STYLE "block"
`define FNX4_L 14
