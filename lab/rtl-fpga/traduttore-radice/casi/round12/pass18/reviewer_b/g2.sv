module t_dirty(input clk, input [31:0] in, output o, output bad); logic [64:0] a, b; logic c; assign o = 1'((a + b) >> 64) ^ c;
 always @(posedge clk) begin a <= {in[0], 32'b0, in}; b <= {in[1], 32'b0, ~in}; c <= in[2]; end assign bad = o != (a[64] ^ b[64] ^ c); endmodule
module t_xnorw(input clk, input [15:0] r, output [142:0] y, output bad); wire [127:0] x = 128'h1_0000_0000 ~^ 128'(r[7:0] >= r[15:8]); assign y = {x, 15'h0};
 assign bad = y != {(r[7:0] >= r[15:8]) ? 128'hffffffff_ffffffff_fffffffe_fffffffe : 128'hffffffff_ffffffff_fffffffe_ffffffff, 15'h0}; endmodule
module t_cmp1(input clk, input [31:0] w0, x0, output q, output bad); logic [31:0] w, x; always @(posedge clk) begin w <= w0; x <= x0; end assign q = {31'b0, &w} < ~{31'b0, (x < w)}; assign bad = !q; endmodule
module t_shr(input clk, input signed [64:0] a, b, output signed [64:0] y, output bad); assign y = (a + b) >>> 130; wire [64:0] s = a + b; assign bad = y != {65{s[64]}}; endmodule
module t_shr33(input clk, input signed [32:0] a, b, output signed [32:0] y, output bad); assign y = (a + b) >>> 64; wire [32:0] s = a + b; assign bad = y != {33{s[32]}}; endmodule
module t_redx(input clk, input c, output logic y, y2, output bad); logic a, d; always_ff @(posedge clk) begin a <= c; d <= a; y <= ^(96'(a) | 96'h8000_0000_0000_0000_0000_0000); y2 <= |(96'(a) & 96'h8000_0000_0000_0000_0000_0001); end
 logic k; always_ff @(posedge clk) k <= 1; assign bad = k & (y != ~d || y2 != d); endmodule
module sub #(parameter P = 1, parameter Q = 3)(input [7:0] a, output [7:0] y, z); assign y = {P, P} >> 1; assign z = 8'(P + 1'b1) + a; endmodule
module t_par(input [7:0] a, output [31:0] y, output bad); sub #(.P(1), .Q(5)) u1(a, y[7:0], ); sub #(.P(1'b1), .Q(5)) u2(a, y[15:8], ); sub #(.P(1'b1)) u3(a, y[23:16], ); sub u4(a, y[31:24], );
 assign bad = y != {8'd0, 8'd1, 8'd1, 8'd0}; endmodule
module subs #(parameter S = 1, parameter Q = 3)(input [3:0] a, output [15:0] y); assign y = (S >>> 1); endmodule
module t_pars(input [3:0] a, output [31:0] y, output bad); subs #(.S(-2)) u1(a, y[15:0]); subs #(.S(32'hffff_fffe)) u2(a, y[31:16]); wire [15:0] g1 = 16'hffff; assign bad = y != {16'hffff, g1}; endmodule
module subq #(parameter S = -2)(output [39:0] y); assign y = S; endmodule
module t_parq(output [79:0] y, output bad); subq #(.S(-2)) u1(y[39:0]); subq #(.S(32'hffff_fffe)) u2(y[79:40]); assign bad = y != {40'h00_ffff_fffe, 40'hff_ffff_fffe}; endmodule
`unconnected_drive pull1
module sp1(input [2:0] i, output [2:0] o); assign o = i; endmodule
`nounconnected_drive
module t_unc(output [2:0] y, output bad); sp1 u(.o(y)); assign bad = y != 7; endmodule
module leaf #(parameter N = 1)(output [7:0] y); assign y = N; endmodule
module mid #(parameter W = 2)(output [7:0] y); defparam l.N = W * 2; leaf l(y); endmodule
module t_defp #(parameter W = 9)(output [15:0] y, output bad); mid #(.W(3)) a(y[7:0]); mid #(.W(5)) b(y[15:8]); assign bad = y != {8'd10, 8'd6}; endmodule
module trib(input en, input [7:0] d, output [7:0] y); assign y = en ? d : 8'bz; endmodule
module t_tric(input en, input [7:0] d, e, output [3:0] y, z, output bad); wire [3:0] h, l; trib u(en, d, {h, l}); trib v(!en, e, {h, l}); assign y = h, z = l; assign bad = {y, z} != (en ? d : e); endmodule
module t_wor(input [3:0] a, b, output [3:0] y, output bad); wor [3:0] w; assign w[0] = a[0]; assign w[0] = b[0]; assign w[3:1] = a[3:1]; assign w[3:1] = b[3:1]; assign y = w; assign bad = y != (a | b); endmodule
module t_pow(input clk, input [5:0] n, output [63:0] y, output bad); function automatic [63:0] two(); return 64'd2; endfunction assign y = two() ** n; assign bad = y != 64'd1 << n; endmodule
module t_powu(input signed [3:0] s, input [1:0] n, output [15:0] y, output bad); assign y = (s ** n) + 16'd0; wire [15:0] u = {12'b0, s}; assign bad = y != (n == 0 ? 1 : n == 1 ? u : n == 2 ? 16'(u * u) : 16'(u * u * u)); endmodule
module t_wcat(input clk, input [7:0] r, output logic [126:0] y, output logic bad); function automatic logic [64:0] f(input [7:0] q); return 65'({64'hffff_ffff_ffff_ffff, 32'h8000_0000 / 32'(q | 8'h1)}); endfunction
 logic [31:0] k; always_ff @(posedge clk) begin y <= 127'(f(r)); k <= 32'h8000_0000 / 32'(r | 8'h1); end logic s; always_ff @(posedge clk) s <= 1; assign bad = s & (y != 127'({33'h1_ffff_ffff, k})); endmodule
module cl(input logic [2:0] data, output logic [2:0] result); logic [2:0] driven, resolved; always_comb begin /* verilator unroll_disable */ for (int i = 0; i < 3; ++i) begin result[i] = resolved[i]; driven[i] = data[i]; end end assign resolved = driven; endmodule
module t_comb(input [2:0] a, output [2:0] y, output bad); cl u(a, y); assign bad = y != a; endmodule
module t_pwl(input clk, input [7:0] a, input [3:0] b, output logic [7:0] y, output bad); logic [7:0] v; always_comb begin v[3:0] = a[3:0]; y = v + 1; end always_comb v[7:4] = b; assign bad = y != 8'({b, a[3:0]} + 1); endmodule
module t_past0(input clk, input [7:0] a, output logic [7:0] y, output bad); logic [7:0] r = 8'h55; logic [7:0] g = 8'h55; always_ff @(posedge clk) begin r <= a; y <= $past(r); g <= r; end
  logic f; always_ff @(posedge clk) f <= 1; assign bad = f & y != h; logic [7:0] h; always_ff @(posedge clk) h <= g; endmodule
module t_stable(input clk, output logic y, output bad); logic [6:0] v = 7'h55; logic f; always_ff @(posedge clk) begin y <= $stable(v); f <= 1; end assign bad = f & !y; endmodule
