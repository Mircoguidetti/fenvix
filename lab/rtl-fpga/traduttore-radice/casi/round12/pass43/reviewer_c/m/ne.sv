package pk;
 typedef struct packed { int unsigned e; int unsigned m; } fmt_t;
 typedef enum int unsigned { FP32 = 0, BF16 = 1, FP16 = 2, FP8 = 3 } fmt_e;
 localparam fmt_t [0:3] ENC = '{'{8, 23}, '{8, 7}, '{5, 10}, '{4, 3}};
 function automatic int unsigned bias(fmt_e f); return 2**(ENC[f].e - 1) - 1; endfunction
endpackage
module ne import pk::*; (input logic clk, input logic [15:0] a, output logic [15:0] q);
 parameter int unsigned Z = bias(BF16);
 always_ff @(posedge clk) q <= a + 16'(bias(FP16)) + 16'(Z);
endmodule
