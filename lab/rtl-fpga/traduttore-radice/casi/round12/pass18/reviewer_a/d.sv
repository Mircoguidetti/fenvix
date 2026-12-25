module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_ord(input clk, input [31:0] a, output ok);
  logic [7:0] p [0:3], q [0:3]; assign p[0]=a[7:0], p[1]=a[15:8], p[2]=a[23:16], p[3]=a[31:24];
  sx u(.x(p), .y(q)); assign ok = q[0] == 8'(p[0]+3) && q[1] == 8'(p[1]+2) && q[2] == 8'(p[2]+1) && q[3] == p[3];
endmodule
module t_ord2(input clk, input [31:0] a, output ok);
  logic [7:0] p [0:3], q [3:0], r [4:1]; assign p[0]=a[7:0], p[1]=a[15:8], p[2]=a[23:16], p[3]=a[31:24];
  assign q = p; always_ff @(posedge clk) r <= p; logic [31:0] z; always_ff @(posedge clk) z <= a; assign ok = q[3] == p[0] && q[2] == p[1] && q[0] == p[3] && r[4] == z[7:0] && r[1] == z[31:24];
endmodule
module t_ord3(input clk, input [31:0] a, output ok);
  logic [7:0] p [0:3], q [3:0]; assign p[0]=a[7:0], p[1]=a[15:8], p[2]=a[23:16], p[3]=a[31:24];
  always_comb begin q = '{default: 0}; q[2:1] = p[0:1]; end assign ok = q[3] == 0 && q[2] == p[0] && q[1] == p[1] && q[0] == 0;
endmodule
module t_inst(input clk, input [3:0] a, input [7:0] b, output ok);
  wire [3:0] c, d; sb u[3:0](.a(a), .b(b), .c(c)); sb v[0:3](.a(a), .b(b), .c(d));
  assign ok = c == {a[3]^b[7], a[2]^b[5], a[1]^b[3], a[0]^b[1]} && d == c;
endmodule
module t_instu(input clk, input [3:0] a, input [7:0] b, output ok);
  wire c [0:3]; wire [1:0] bb [0:3]; assign bb[0] = b[1:0], bb[1] = b[3:2], bb[2]=b[5:4], bb[3]=b[7:6]; sb u[3:0](.a(a[0]), .b(bb), .c(c));
  assign ok = c[0] == (a[0]^b[1]) && c[3] == (a[0]^b[7]) && c[1] == (a[0]^b[3]);
endmodule
module t_fe(input clk, input [23:0] a, output logic ok);
  logic [2:0][7:0] m; logic [3:1] n [2:0]; int s, t; assign m = a;
  always_comb begin s = 0; foreach (m[i,j]) s += m[i][j] ? i*8+j : 0; t = 0; for (int k = 0; k < 24; k++) if (a[k]) t += k;
   foreach (n[i,j]) n[i][j] = a[i*4+j]; ok = s == t && n[2] == a[11:9] && n[0] == a[3:1]; end
endmodule
module t_q(input clk, input a, output ok);
  logic [2:0][0:7] m [4:7][3:1];
  assign ok = $bits(m) == 24*12 && $left(m) == 4 && $right(m,2) == 1 && $size(m,3) == 3 && $high(m,4) == 7 && $increment(m) == -1 && $increment(m,2) == 1 && $dimensions(m) == 4 && $unpacked_dimensions(m) == 2 && $low(m,1) == 4;
endmodule
module t_un(input clk, input [31:0] a, output ok);
  typedef union packed {logic [31:0] w; logic [3:0][7:0] b; struct packed {logic [15:0] h; logic signed [15:0] l;} s;} U; U u, v;
  always_comb begin u.w = a; v = u; v.b[2] = ~a[7:0]; v.s.l = u.s.l >>> 4; end assign ok = v.w == {a[31:24], ~a[7:0], {4{a[15]}}, a[15:4]};
endmodule
module t_en(input clk, input [7:0] a, output logic ok);
  typedef enum logic [2:0] {A = 1, B, C = 5, D} E; E s; always_ff @(posedge clk) case (s) A: s <= B; B: s <= C; C: s <= a[0] ? D : A; D: s <= E'(a[2:0]); default: s <= s.first; endcase
  logic [2:0] r; always_ff @(posedge clk) case (r) 1: r <= 2; 2: r <= 5; 5: r <= a[0] ? 6 : 1; 6: r <= a[2:0]; default: r <= 1; endcase
  assign ok = s == r && s.num == 4;
endmodule
module t_if(input clk, input [7:0] a, input b, c, output logic ok);
  bi #(8) i(clk); pr p(i.m, a, b); co q(i.s, c); logic [7:0] g, h; always_ff @(posedge clk) if (i.hs()) g <= i.d; always_ff @(posedge clk) if (b & c) h <= a; assign ok = g == h;
endmodule
module pr(bi.m m, input [7:0] a, input b); assign m.d = a; assign m.v = b; endmodule
module co(bi.s s, input c); assign s.r = c; endmodule
module t_ifa(input clk, input [15:0] a, output logic ok);
  bi #(8) i[0:1](clk); for (genvar g = 0; g < 2; g++) begin : k pr p(i[g], a[g*8 +: 8], 1'b1); co q(i[g], a[g]); end assign ok = {i[1].d, i[0].d} == a && {i[1].r, i[0].r} == a[1:0];
endmodule
module t_pt(input clk, input [15:0] a, output logic ok);
  function automatic logic [15:0] sw(input logic [1:0][7:0] x); sw = {x[0], x[1]}; endfunction
  typedef struct packed {logic [3:0] a; logic [1:0][2:0] b; logic [5:0] c;} S; S s; assign s = S'(sw(a)); logic [15:0] r; assign r = {a[7:0], a[15:8]};
  S t; always_comb begin t = s; t.b[1][2:1] = 2'b10; t.b[0] += 3'd1; t.c[3 -: 2] = ~t.c[3 -: 2]; end assign ok = t == {r[15:12], 2'b10, r[9], r[8:6] + 3'd1, r[5:4], ~r[3:2], r[1:0]};
endmodule
module t_as(input clk, input [15:0] a, output logic ok);
  logic [7:0] x, y; logic c; always_comb begin {c, x} = a[7:0] + a[15:8]; {y[3:0], y[7:4]} = a[7:0]; end wire [8:0] z = {1'b0, a[7:0]} + {1'b0, a[15:8]}; assign ok = {c, x} == z && y == {a[3:0], a[7:4]};
endmodule
module t_mi(input clk, input [2:0] i, input [7:0] a, input w, output logic ok);
  logic [7:0] m [4:7]; logic [7:0] r0, r1, r2, r3; always_ff @(posedge clk) if (w) m[4 + i[1:0]] <= a; always_ff @(posedge clk) if (w) case (i[1:0]) 0: r0 <= a; 1: r1 <= a; 2: r2 <= a; 3: r3 <= a; endcase
  assign ok = m[4] == r0 && m[5] == r1 && m[6] == r2 && m[7] == r3;
endmodule
module t_pg(input clk, input [7:0] a, output logic ok);
  parameter int T [4] = '{3, 5, 7, 9}; localparam logic [3:0][7:0] R = {8'd9, 8'd7, 8'd5, 8'd3}; assign ok = T[a[1:0]] == R[a[1:0]];
endmodule
module t_fl(input clk, input [7:0] a, output logic ok);
  localparam real X = 2.5; localparam int N = X * 3; localparam int M = -2.5; localparam int K = $rtoi(3.9); localparam int C = $ceil(100.0/7); logic [N-1:0] v; assign v = a; assign ok = N == 8 && M == -3 && K == 3 && C == 15;
endmodule
module t_db(input clk, input [7:0] a, output logic ok);
  int i, n; always_comb begin i = 0; n = 0; do begin if (a[i]) n++; i++; end while (i < 8); ok = n == $countones(a) && $onehot(a) == (n == 1) && $onehot0(a) == (n < 2); end
endmodule
module t_sv(input clk, input signed [7:0] a, input [2:0] n, output logic ok);
  logic signed [7:0] x, y, z; always_comb begin x = a; x >>>= n; y = a; for (int k = 0; k < n; k++) y = {y[7], y[7:1]}; z = a; z /= 3; ok = x == y && z == (a < 0 ? -(-int'(a) / 3) : int'(a) / 3); end
endmodule
