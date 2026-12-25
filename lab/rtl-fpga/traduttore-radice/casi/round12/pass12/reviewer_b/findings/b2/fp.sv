//T fadd
//T fmul
//T fdiv
//T cordic
//T i2f
//T booth
//T wallace
//T sqrt
//T fir
//T sat
typedef struct packed { logic s; logic [7:0] e; logic [22:0] m; } f32;
module fadd (input logic clk, input f32 a, b, input logic sub, output f32 y, output logic [4:0] fl);
  f32 x, w; logic [26:0] mx, mw, al; logic [27:0] sm; logic [4:0] lz; logic st; logic signed [9:0] ex; logic eff; f32 r;
  always_comb begin
    x = a; w = b; w.s = b.s ^ sub; if ({b.e,b.m} > {a.e,a.m}) begin x = b; x.s = b.s ^ sub; w = a; end
    mx = {|x.e, x.m, 3'b0}; mw = {|w.e, w.m, 3'b0}; al = mw >> (x.e - w.e); st = |(mw & ~(27'h7ffffff << (x.e - w.e))); al[0] |= st; eff = x.s ^ w.s;
    sm = eff ? {1'b0,mx} - {1'b0,al} : {1'b0,mx} + {1'b0,al}; lz = 0; for (int i=0;i<=27;i++) if (sm[i]) lz = 5'(27-i);
    ex = $signed({2'b0,x.e}) + 1 - $signed({5'b0,lz}); sm = sm << lz; r.s = x.s; 
    if (sm == 0) r = '0; else if (ex <= 0) r = {x.s, 31'b0}; else if (ex >= 255) r = {x.s, 8'hff, 23'h0}; else begin r.e = ex[7:0]; r.m = sm[26:4]; if (sm[3] && (sm[2:0] != 0 || sm[4])) {r.e, r.m} = {r.e, r.m} + 31'd1; end
    if (&x.e) r = (|x.m || (&w.e && eff)) ? 32'h7fc00000 : x;
  end
  always_ff @(posedge clk) begin y <= r; fl <= {&x.e & |x.m, 1'b0, ex >= 255, ex <= 0, |sm[3:0]}; end
endmodule
module fmul (input f32 a, b, output f32 y, output logic nan); logic [47:0] p; logic signed [9:0] e; logic g, s;
  assign p = {24'b0,1'b1,a.m} * {24'b0,1'b1,b.m};
  always_comb begin e = signed'(10'(a.e)) + signed'(10'(b.e)) - 10'sd127 + 10'(p[47]); y.s = a.s^b.s; {g,s} = p[47] ? {p[23], |p[22:0]} : {p[22], |p[21:0]}; y.m = p[47] ? p[46:24] : p[45:23]; y.e = e[7:0]; {y.e,y.m} += 31'(g & (s | y.m[0])); if (e < 1) {y.e,y.m} = '0; else if (e > 254) begin y.e = '1; y.m = '0; end nan = (&a.e & |a.m) | (&b.e & |b.m); end endmodule
module fdiv (input logic clk, rst, go, input logic [23:0] n, d, output logic [24:0] q, output logic bz, output logic [7:0] sq, sr, input logic signed [7:0] sa, sb);
  logic [24:0] r, dd; logic [4:0] c; wire signed [25:0] t = $signed({r, 1'b0}) - $signed({1'b0, dd});
  always_ff @(posedge clk) if (rst) {bz,q,r,c,dd} <= '0; else if (go & ~bz) begin bz <= 1; r <= {1'b0,n}; dd <= {1'b0,d}; c <= 24; q <= 0; end else if (bz) begin q <= {q[23:0], ~t[25]}; r <= t[25] ? {r[23:0],1'b0} : t[24:0]; c <= c - 1; if (c == 0) bz <= 0; end
  assign sq = sb == 0 ? '1 : sa / sb, sr = sb == 0 ? sa : sa % sb;
endmodule
module cordic #(W=16,N=8)(input logic clk, input logic signed [W-1:0] xi, yi, zi, output logic signed [W-1:0] xo, yo, zo);
  logic signed [W-1:0] x [0:N], y [0:N], z [0:N]; localparam logic [W-1:0] AT [N] = '{16'd8192,16'd4836,16'd2555,16'd1297,16'd651,16'd326,16'd163,16'd81};
  always_comb begin x[0] = xi; y[0] = yi; z[0] = zi; end
  for (genvar i=0;i<N;i++) begin : s wire neg = z[i][W-1]; always_ff @(posedge clk) begin x[i+1] <= neg ? x[i] + (y[i]>>>i) : x[i] - (y[i]>>>i); y[i+1] <= neg ? y[i] - (x[i]>>>i) : y[i] + (x[i]>>>i); z[i+1] <= neg ? z[i] + $signed(AT[i]) : z[i] - $signed(AT[i]); end end
  assign {xo,yo,zo} = {x[N],y[N],z[N]};
endmodule
module i2f (input logic signed [31:0] i, output logic [31:0] f, output logic signed [31:0] b); logic [31:0] a, n; logic [4:0] l; logic [30:0] r;
  always_comb begin a = i < 0 ? -i : i; l = '0; for (int k=31;k>=0;k--) if (a[k]) begin l = 5'(31-k); break; end n = a << l; r = {8'(158 - l), n[30:8]} + 31'(n[7] & (|n[6:0] | n[8])); f = i == 0 ? 0 : {i[31], r}; end
  always_comb begin automatic logic [7:0] e = f[30:23]; b = '0; if (e >= 127) begin b = e > 157 ? 32'h7fffffff : 32'({1'b1,f[22:0],8'b0} >> (158-e)); if (f[31]) b = -b; end end endmodule
module booth #(N=16)(input logic signed [N-1:0] a, b, output logic signed [2*N-1:0] p); logic signed [2*N-1:0] pp [N/2]; wire [N:0] bb = {b,1'b0};
  for (genvar i=0;i<N/2;i++) begin wire [2:0] s = bb[2*i+:3]; always_comb case (s) 1,2: pp[i] = (2*N)'(a) <<< (2*i); 3: pp[i] = (2*N)'(a) <<< (2*i+1); 4: pp[i] = -((2*N)'(a) <<< (2*i+1)); 5,6: pp[i] = -((2*N)'(a) <<< (2*i)); default: pp[i] = 0; endcase end
  always_comb begin p = 0; foreach (pp[i]) p += pp[i]; end endmodule
module wallace (input [7:0] a, b, c, d, output [9:0] s); wire [8:0] s1, c1, s2, c2; assign s1 = a^b^c, c1 = {(a&b)|(b&c)|(a&c),1'b0}; assign s2 = s1^c1^{1'b0,d}; assign c2 = (s1&c1)|(c1&d)|(s1&d); assign s = s2 + {c2,1'b0}; endmodule
module sqrt (input logic [31:0] x, output logic [15:0] r, output logic [16:0] rem); always_comb begin logic [17:0] a, t; logic [15:0] q; a = 0; q = 0; for (int i=15;i>=0;i--) begin a = {a[15:0], x[2*i+:2]}; t = {q, 2'b01}; if (a >= t) begin a -= t; q = {q[14:0],1'b1}; end else q = {q[14:0],1'b0}; end r = q; rem = a[16:0]; end endmodule
module fir #(T=7)(input logic clk, ce, rst, input logic signed [11:0] x, input logic cw, input logic [2:0] ca, input logic signed [9:0] cd, output logic signed [15:0] y);
  logic signed [11:0] dl [T]; logic signed [9:0] co [T]; logic signed [24:0] acc;
  always_ff @(posedge clk) begin if (cw && ca < T) co[ca] <= cd; if (rst) dl <= '{T{12'sd0}}; else if (ce) begin dl[0] <= x; dl[1:T-1] <= dl[0:T-2]; end end
  always_comb begin acc = 25'sd64; for (int i=0;i<T;i++) acc += dl[i] * co[i]; end
  always_ff @(posedge clk) if (ce) y <= acc[24:22] inside {3'b000,3'b111} ? acc[22:7] : {acc[24],{15{~acc[24]}}};
endmodule
module sat (input logic signed [7:0] a, b, input logic [1:0] m, output logic signed [7:0] s, output logic v, output logic [7:0] u, output logic signed [15:0] mac); logic signed [8:0] t;
  always_comb begin t = m[0] ? a - b : a + b; v = t[8] ^ t[7]; s = v ? (t[8] ? -8'sd128 : 8'sd127) : t[7:0]; u = m[1] ? 8'(($unsigned(a) + $unsigned(b) + 1) >> 1) : 8'(a) >>> m; mac = a * b + (16'(s) <<< m); end endmodule
