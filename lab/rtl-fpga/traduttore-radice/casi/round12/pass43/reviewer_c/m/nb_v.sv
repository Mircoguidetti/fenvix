package pk;
 typedef struct packed { int unsigned e; int unsigned m; } fmt_t;
 typedef enum int unsigned { FP32 = 0, BF16 = 1, FP16 = 2, FP8 = 3 } fmt_e;
 localparam fmt_t [0:3] ENC = '{'{8, 23}, '{8, 7}, '{5, 10}, '{4, 3}};
 function automatic int unsigned width(fmt_e f); return ENC[f].e + ENC[f].m + 1; endfunction
 function automatic int unsigned bias(fmt_e f); return 2**(ENC[f].e - 1) - 1; endfunction
 function automatic int unsigned sumw(); sumw = 0; for (int unsigned i = 0; i < 4; i++) sumw += width(fmt_e'(i)); endfunction
endpackage
module nb import pk::*; #(parameter fmt_e F = BF16)(input logic clk, input logic [width(F)-1:0] a, output logic [width(F)-1:0] q); always_ff @(posedge clk) q <= ~a; endmodule
module nc import pk::*; #(parameter fmt_e F = BF16)(input logic clk, input logic [15:0] a, output logic [15:0] q); always_ff @(posedge clk) q <= a + 16'(bias(F)); endmodule
module nd import pk::*; #(parameter fmt_e F = BF16)(input logic clk, input logic [15:0] a, output logic [15:0] q); localparam int E = ENC[F].e; always_ff @(posedge clk) q <= a + 16'(E); endmodule
