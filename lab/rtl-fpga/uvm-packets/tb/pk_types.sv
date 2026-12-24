// What the host reads next to an error, to write the same message as today's bench, and the counters of the last stop.
package pk_types;
  typedef struct packed {                   // 320 bits; core: every field, bus: the a_ group and the last five
    logic [31:0] a_addr;  logic [3:0] a_size, a_src;  logic [2:0] a_param, a_op;  logic [7:0] a_mask;
    logic [31:0] b_addr;  logic [3:0] b_size;  logic [2:0] b_op;  logic [1:0] b_param;
    logic [31:0] c_addr;  logic [3:0] c_size;  logic [2:0] c_op, c_param;  logic [1:0] c_src;
    logic [31:0] c_block, d_block;          // of the operation in progress
    logic [2:0]  d_op, d_sink, e_sink;  logic [1:0] d_src, d_param;
    logic [31:0] window_from, age_addr, age_since;
    logic        started;  logic [2:0] age_channel;
  } text_t;
  typedef struct packed { logic [31:0] requests, longest, upgrades, gives; logic [15:0] windows; } stats_t;
endpackage
