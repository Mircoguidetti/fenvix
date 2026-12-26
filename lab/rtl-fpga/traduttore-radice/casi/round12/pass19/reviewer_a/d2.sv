module inst(input [3:0] a, input signed [7:0] s, output [3:0] y, output signed [3:0] z); assign y = a + s[7:4]; assign z = s[3:0]; endmodule
primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
primitive p3(output y, input a, b, c); table 0 0 ? : 1; 1 0 ? : 0; b 1 1 : 1; ? 1 0 : 0; endtable endprimitive
primitive p4(output y, input a, b, c); table 0 0 ? : 1; 1 0 ? : 0; 0 1 1 : 1; 1 1 1 : 0; endtable endprimitive
primitive p5(output y, input a, b, c); table 1 1 ? : 1; 1 ? 1 : 1; ? 1 1 : 1; 0 0 ? : 0; 0 ? 0 : 0; ? 0 0 : 0; endtable endprimitive
interface bus #(W = 4) (input logic clk); logic [W-1:0] d; logic v; modport m(output d, v, import inc), s(input d, v, clk); function automatic [W-1:0] inc(input [W-1:0] x); return x + 1; endfunction endinterface
module src(bus.m b, input [3:0] a); assign b.d = b.inc(a); assign b.v = ^a; endmodule
module snk(bus.s b, output logic [3:0] y); always_ff @(posedge b.clk) if (b.v) y <= b.d; endmodule
package pk; typedef struct packed { logic [3:0] a; logic signed [3:0] b; } s_t; localparam s_t Z = '{a: 3, b: -2}; function automatic s_t sw(input s_t x); return '{a: x.b, b: x.a}; endfunction typedef enum {I, R, D} st; endpackage
module t_cp(input clk, input a, input rst, output logic [3:0] n);
  initial n = 5; cover property (@(posedge clk) a) n <= n + 1;
endmodule
module t_cp2(input clk, input a, input rst, output logic [3:0] n);
  always @(posedge clk) if (rst) n <= 0; else cover (a) n <= n + 1;
endmodule
module t_dfa(input clk, input [7:0] a, output [7:0] y);
  function automatic [7:0] f(input [7:0] x, input [7:0] k = 8'd3); return x + k; endfunction assign y = f(a) ^ f(.k(a), .x(1)) ^ f(a, );
endmodule
module t_pt(input clk, input signed [3:0] a, input [15:0] x, output [15:0] y, output [7:0] z, w, v);
  inst i[3:0](x, {x,a,x[3:0]}, y, ); inst j(.a(a), .s(a), .z(z), .y(w)); inst k(.a(x[7:0]), .s(a + 4'sd3), .z(), .y(v));
endmodule
module t_udp(input clk, input [3:0] a, b, input s, output [3:0] y); mux2 m0(y[0], a[0], b[0], s); mux2 m1(y[1], a[1], b[1], s); endmodule
module t_udpv(input clk, input [3:0] a, b, input s, output [3:0] y); mux2 m[3:0](y, a, b, s); endmodule
module t_udp4(input clk, input [2:0] a, output y); p4 m(y, a[0], a[1], a[2]); endmodule
module t_udp5(input clk, input [2:0] a, output y); p5 m(y, a[0], a[1], a[2]); endmodule
module t_udpx(input clk, input [2:0] a, output y); p5 m(y, a[0] & a[1], ~a[1], a[2] ^ a[0]); endmodule
module t_if(input clk, input [3:0] a, output [3:0] y, z); bus b(clk); bus c[2](clk); src s(b, a); snk k(b, y); src t(c[1], a ^ 4'd3); snk u(c[1], z); endmodule
module t_pk(input clk, input [7:0] a, output [7:0] y, output [15:0] z, output logic [1:0] w); import pk::*; s_t x; assign x = sw(a); assign y = x ^ Z; assign z = x.b + pk::Z.b; st s; always_ff @(posedge clk) begin case (s) I: s <= a[0] ? R : I; R: s <= st'(s + 1); default: s <= I; endcase end assign w = s; endmodule
module t_cast(input clk, input signed [7:0] a, input [7:0] b, output [15:0] y, z, w, v, u);
  assign y = signed'(b) + a; assign z = 16'(signed'(b[3:0])); assign w = (16)'(a + b); assign v = shortint'(a) * 8'sd3; assign u = byte'(b * 3) ;
endmodule
module t_cast2(input clk, input signed [7:0] a, input [7:0] b, output [15:0] y, z, w, v, u);
  typedef logic signed [3:0] n4; typedef logic [3:0] u4; assign y = n4'(b); assign z = u4'(a) + 8'sd0; assign w = int'(a) >>> 1; assign v = 6'(n4'(b)) ; assign u = unsigned'(a) + 16'sd0;
endmodule
module t_gfor(input clk, input [15:0] a, output [15:0] y, output [3:0] z);
  localparam N = 4; genvar g; generate for (g = 0; g < N; g++) begin : l localparam K = g * 3; wire [3:0] t; if (g == 0) assign t = a[3:0]; else if (g % 2) assign t = l[g-1].t + a[g*4 +: 4]; else begin : e wire [3:0] q = l[g-1].t ^ K; assign t = q; end assign y[g*4 +: 4] = t; end endgenerate assign z = l[2].e.q;
endmodule
module t_cf(input clk, input [7:0] d, input r, output logic [15:0] c);
  function automatic [15:0] nx(input [15:0] c, input [7:0] d); for (int i = 7; i >= 0; i--) begin c = (c << 1) ^ ((c[15] ^ d[i]) ? 16'h1021 : 0); end return c; endfunction always_ff @(posedge clk or negedge r) if (!r) c <= '1; else c <= nx(c, d);
endmodule
module t_var(input clk, input [7:0] a, output [7:0] y); var logic [7:0] t = a; assign y = t; endmodule
module t_wi(input clk, input [7:0] a, output [7:0] y); wire [7:0] t = a; assign y = t; endmodule
module t_nba(input clk, input [2:0] a, output logic [7:0] y, z);
  int i; always_ff @(posedge clk) begin for (i = 0; i < 4; i++) y[i] <= y[i+1] ^ a[0]; y[i] <= a[1]; i = i + 1; z[i] <= a[2]; end
endmodule
module t_mem(input clk, input [3:0] w, r, input [7:0] d, input [1:0] be, input we, output logic [7:0] q, p);
  logic [7:0] m [16]; always_ff @(posedge clk) begin if (we) for (int i = 0; i < 2; i++) if (be[i]) m[w][i*4 +: 4] <= d[i*4 +: 4]; q <= m[r]; end assign p = m[r ^ 1];
endmodule
