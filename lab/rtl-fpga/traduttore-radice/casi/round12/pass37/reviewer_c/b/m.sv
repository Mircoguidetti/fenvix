package p; typedef struct packed {int unsigned w; int unsigned d;} cfg_t; localparam cfg_t C='{w:4,d:16}; localparam int N=4; function automatic int mx(int a,int b); return a>b?a:b; endfunction typedef enum int {E0,E1,E2,E3} e_t; localparam int A[2]='{4,8}; endpackage
module m1 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<C.w;l++) y[C.w-1-l] = a[l]; endmodule
module m2 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<N;l++) y[p::N-1-l] = a[l]; endmodule
module m3 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<N;l++) y[A[0]-1-l] = a[l]; endmodule
module m4 import p::*; #(parameter cfg_t CF=C) (input logic [3:0] a, output logic [CF.w-1:0] y); for (genvar i=0;i<CF.w;i++) assign y[CF.w-1-i] = a[i]; endmodule
module m5 import p::*; (input logic [3:0] a, output logic [3:0] y); localparam int M=mx(4,2); for (genvar i=0;i<M;i++) assign y[M-1-i] = a[i]; endmodule
module m6 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<4;l++) y[E3-l] = a[l]; endmodule
module m7 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<4;l++) y[(N>2?N:2)-1-l] = a[l]; endmodule
module m8 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<4;l++) y[2**2-1-l] = a[l]; endmodule
module m9 import p::*; (input logic clk, input logic [3:0] w, input logic [7:0] d, input logic [3:0] a, output logic [7:0] y); logic [7:0] m[1<<$clog2(9)]; always_ff @(posedge clk) begin if (w[0]) m[a] <= d; y<=m[a]; end endmodule
module m10 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [7:0] a, output logic [7:0] y); logic [7:0] m[16]; always_ff @(posedge clk) begin if (w) m[a[$clog2(16)-1:0]] <= d; y<=m[a[$clog2(16)-1:0]]; end endmodule
module m11 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [15:0] a, output logic [7:0] y); logic [7:0] m[4][16]; always_ff @(posedge clk) begin if (w) m[a[$clog2(16)+:2]][a[$clog2(16)-1:0]] <= d; y<=m[a[$clog2(16)+:2]][a[$clog2(16)-1:0]]; end endmodule
module m12 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [15:0] a, output logic [15:0][7:0] y); always_ff @(posedge clk) begin if (w) y[a >> $clog2(4096)] <= d; end endmodule
module m13 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [15:0] a, output logic [15:0][7:0] y); always_ff @(posedge clk) begin if (w) y[a[15:12]] <= d; end endmodule
module m14 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [3:0] a, output logic [15:0][7:0] y); always_ff @(posedge clk) begin if (w) y[a ^ $clog2(16)'(3)] <= d; end endmodule
module m15 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [3:0] a, output logic [15:0][7:0] y); always_ff @(posedge clk) begin if (w) y[$clog2(16)'(a+1)] <= d; end endmodule
module m16 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [3:0] a, output logic [15:0][7:0] y); always_ff @(posedge clk) begin if (w) y[(a+1) % 16] <= d; end endmodule
module m17 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [3:0] a, output logic [15:0][7:0] y); always_ff @(posedge clk) begin if (w) y[a == 15 ? 0 : a+1] <= d; end endmodule
module m18 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [15:0] a, output logic [15:0][7:0] y); localparam int LO=$clog2(4); always_ff @(posedge clk) begin if (w) y[a[LO +: $clog2(16)]] <= d; end endmodule
module m19 import p::*; (input logic clk, input logic w, input logic [7:0] d, input logic [15:0] a, output logic [15:0][7:0] y); always_ff @(posedge clk) begin if (w) y[(a >> $clog2(4)) & 4'hf] <= d; end endmodule
