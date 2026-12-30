// softmax-ish unit: max finder, exp LUT with interpolation, reciprocal by newton, state machine with nested functions; tables as packed localparams from functions
package smp; localparam int N = 8; typedef logic signed [15:0] q88_t; typedef logic [17:0] u018_t; typedef u018_t tab_t [0:16];
 function automatic tab_t mk_exp(); longint unsigned v; v = 64'd131072; for (int i = 0; i <= 16; i++) begin mk_exp[i] = u018_t'(v); v = (v * 64'd123171) >> 17; end endfunction
 localparam tab_t EXP = mk_exp();
 function automatic u018_t interp(input logic [7:0] x); logic [35:0] p; p = 36'(EXP[x[7:4]] - EXP[5'(x[7:4]) + 1]) * x[3:0]; return EXP[x[7:4]] - u018_t'(p >> 4); endfunction
 function automatic u018_t expn(input logic [15:0] d); expn = interp(d[7:0]) >> d[11:8]; if (|d[15:12]) expn = '0; endfunction
endpackage
module smax import smp::*; (input logic clk_i, input logic rst_i, input logic start_i, input q88_t x_i [N], output logic busy_o, output logic valid_o, output logic [15:0] p_o, output logic [2:0] idx_o);
 typedef enum logic [2:0] {IDLE, MAX, EXPS, SUM, NR1, NR2, MUL} st_t; st_t st; q88_t x [N], mx; u018_t e [N]; logic [20:0] sum; logic [2:0] i; logic [4:0] sh; logic [31:0] r; logic [1:0] it;
 function automatic q88_t maxof(input q88_t v [N]); maxof = v[0]; for (int k = 1; k < N; k++) if (v[k] > maxof) maxof = v[k]; endfunction
 function automatic logic [4:0] msb(input logic [20:0] v); msb = '0; for (int k = 0; k < 21; k++) if (v[k]) msb = 5'(k); endfunction
 wire [31:0] sn = 32'(sum) << (5'd20 - msb(sum)); wire [63:0] t1 = 64'(r) * sn; wire [31:0] t2 = 32'h0020_0000 - 32'(t1 >> 20); wire [63:0] t3 = 64'(r) * t2; wire [49:0] pr = e[i] * r;
 always_ff @(posedge clk_i) begin
  valid_o <= 1'b0;
  unique case (st)
   IDLE: if (start_i) begin x <= x_i; st <= MAX; i <= '0; end
   MAX: begin mx <= maxof(x); st <= EXPS; end
   EXPS: begin e[i] <= expn(16'(mx - x[i])); i <= i + 3'd1; if (i == 3'(N-1)) begin st <= SUM; sum <= '0; end end
   SUM: begin sum <= sum + e[i]; i <= i + 1'b1; if (&i) begin st <= NR1; it <= '0; end r <= 32'h0010_0000; end
   NR1: begin r <= 32'(t3 >> 20); it <= it + 1; if (it == 2'd2) st <= NR2; end
   NR2: begin sh <= msb(sum); st <= MUL; i <= '0; end
   MUL: begin p_o <= 16'(pr >> (sh + 5'd4)); idx_o <= i; valid_o <= 1'b1; i <= i + 1; if (i == 7) st <= IDLE; end
   default: st <= IDLE;
  endcase
  if (rst_i) st <= IDLE;
 end
 assign busy_o = st != IDLE;
endmodule
