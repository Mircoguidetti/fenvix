// float normaliser parametrised over formats with a config array; int2fp, fp2int, compare, minmax; layernorm accumulate
package fpk; typedef struct packed { int unsigned e; int unsigned m; } fmt_t; typedef enum int unsigned { FP32 = 0, BF16 = 1, FP16 = 2, FP8 = 3 } fmt_e; localparam fmt_t [0:3] ENC = '{'{8, 23}, '{8, 7}, '{5, 10}, '{4, 3}}; function automatic int unsigned width(fmt_e f); return ENC[f].e + ENC[f].m + 1; endfunction function automatic int unsigned bias(fmt_e f); return 2**(ENC[f].e - 1) - 1; endfunction function automatic int unsigned maxw(); int unsigned r = 0; for (int i = 0; i < 4; i++) r = width(fmt_e'(i)) > r ? width(fmt_e'(i)) : r; return r; endfunction endpackage
module i2f import fpk::*; #(parameter fmt_e F = FP32, parameter int IW = 32) (input logic [IW-1:0] i, input logic sg, output logic [width(F)-1:0] o);
 localparam int E = ENC[F].e, M = ENC[F].m; logic s; logic [IW-1:0] a, nm; logic [$clog2(IW)-1:0] lz; logic z; logic [E:0] ex; logic [M+1:0] rn; logic g, st; localparam int PW = IW > M + 3 ? IW : M + 3; logic [PW-1:0] pw;
 assign s = sg & i[IW-1]; assign a = s ? -i : i;
 always_comb begin lz = '0; z = 1'b1; for (int k = 0; k < IW; k++) if (a[k]) begin lz = $clog2(IW)'(IW - 1 - k); z = 1'b0; end end
 assign nm = a << lz; assign pw = PW'(nm) << (PW - IW); assign g = pw[PW-2-M]; if (PW > M + 2) assign st = |pw[PW-3-M:0]; else assign st = 1'b0;
 assign rn = {1'b0, pw[PW-1 -: M+1]} + (g & (st | pw[PW-1-M])); 
 always_comb begin ex = (E+1)'(bias(F) + IW - 1 - lz) + rn[M+1]; o = z ? '0 : (bias(F) + IW - 1 - lz + rn[M+1] >= 2**E - 1) ? {s, {E{1'b1}}, {M{1'b0}}} : {s, ex[E-1:0], rn[M-1:0] & {M{~rn[M+1]}}}; end
endmodule
module f2i import fpk::*; #(parameter fmt_e F = FP32, parameter int OW = 8) (input logic [width(F)-1:0] f, output logic signed [OW-1:0] o, output logic nv);
 localparam int E = ENC[F].e, M = ENC[F].m; wire [E-1:0] e = f[M +: E]; wire [M:0] mm = {|e, f[M-1:0]}; wire signed [E+1:0] sh = $signed({2'b0, e}) - signed'((E+2)'(bias(F))); logic [M+OW:0] w; 
 always_comb begin w = '0; nv = 1'b0; o = '0; if (sh >= OW) begin nv = 1; o = f[E+M] ? {1'b1, {OW-1{1'b0}}} : {1'b0, {OW-1{1'b1}}}; end else if (sh >= 0) begin w = (M+OW+1)'(mm) << sh; if (|w[M+OW:M+OW-1] && !(f[E+M] && w[M+OW:M] == (1 << (OW-1)))) begin nv = 1; o = f[E+M] ? {1'b1, {OW-1{1'b0}}} : {1'b0, {OW-1{1'b1}}}; end else o = f[E+M] ? -w[M +: OW] : w[M +: OW]; end end
endmodule
module norm import fpk::*; (input logic clk, input logic [31:0] x, input logic sg, output logic [31:0] o32, output logic [15:0] o16, obf, output logic [7:0] o8, output logic signed [7:0] b8, output logic nv, output logic signed [15:0] h16, input logic [15:0] fa, fb, output logic lt, eq, output logic [15:0] mx);
 logic [maxw()-1:0] r [4]; for (genvar g = 0; g < 4; g++) begin : gg logic [width(fmt_e'(g))-1:0] q; i2f #(.F(fmt_e'(g)), .IW(g == 3 ? 8 : 32)) u (.i(x[(g == 3 ? 8 : 32)-1:0]), .sg, .o(q)); always_ff @(posedge clk) r[g] <= maxw()'(q); end
 assign o32 = r[FP32], obf = r[BF16][15:0], o16 = r[FP16][15:0], o8 = r[FP8][7:0]; f2i #(.F(FP32), .OW(8)) c (.f(x), .o(b8), .nv(nv)); f2i #(.F(FP16), .OW(16)) d (.f(fa), .o(h16), .nv());
 function automatic logic flt(logic [15:0] a, b); if (&a[14:10] && |a[9:0] || &b[14:10] && |b[9:0]) return 0; if (~|a[14:0] && ~|b[14:0]) return 0; if (a[15] != b[15]) return a[15]; return a[15] ? a[14:0] > b[14:0] : a[14:0] < b[14:0]; endfunction
 assign lt = flt(fa, fb), eq = !flt(fa, fb) && !flt(fb, fa), mx = flt(fa, fb) ? fb : fa;
endmodule
