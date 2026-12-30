package fpk;
 localparam int NF = 4;
 typedef enum int unsigned {FP32, BF16, FP16, FP8} fmt_e;
 localparam int unsigned E [0:NF-1] = '{8, 8, 5, 4};
 localparam int unsigned M [0:NF-1] = '{23, 7, 10, 3};
 function automatic int unsigned width(fmt_e f); return E[f] + M[f] + 1; endfunction
 function automatic int unsigned maxw(); int unsigned r; r = 0; for (int i = 0; i < NF; i++) if (width(fmt_e'(i)) > r) r = width(fmt_e'(i)); return r; endfunction
endpackage
module nt(input logic clk, input logic [fpk::maxw()-1:0] a, output logic [fpk::maxw()-1:0] q); always_ff @(posedge clk) q <= ~a; endmodule
