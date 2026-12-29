module h01(input logic clk, input logic [7:0] a, b, input logic ea, eb, output logic [7:0] y); wire [7:0] bus; assign bus = ea ? a : 8'bz; assign bus = eb && !ea ? b : 'z; always_ff @(posedge clk) y <= bus; endmodule
module h02_io(inout wire [3:0] p, input logic oe, input logic [3:0] o, output logic [3:0] i); assign p = oe ? o : 4'bz; assign i = p; endmodule
module h02(input logic clk, input logic oe, input logic [3:0] a, b, output logic [3:0] x, y); wire [3:0] w; h02_io u(w, oe, a, x); h02_io v(w, ~oe, b, y); endmodule
module h03(input logic clk, input logic [7:0] a, b, c, output logic [7:0] y); always @(a or b) y = a & b ^ c; endmodule
module h04 #(parameter N = 8, W = 6)(input logic [N*W-1:0] x, output logic [W+3-1:0] y); generate if (N == 1) assign y = x; else begin logic [W+2:0] l, r; h04 #(N/2, W) u(x[N*W/2-1:0], l); h04 #(N-N/2, W) v(x[N*W-1:N*W/2], r); assign y = l + r; end endgenerate endmodule
module h05(input logic clk, input logic en, input logic [3:0] d, output logic [3:0] q, r); always_ff @(posedge clk iff en) q <= d; always_ff @(posedge clk) if ($rose(en)) r <= $past(d); else if ($fell(en)) r <= d; endmodule
module h06(input logic clk, input logic [7:0] a, output logic [7:0] y, z, w); always_comb begin for (int i = 0, j = 7; i < 8; i++, j--) y[i] = a[j]; {<<{z}} = a; {<<2{w}} = a; end endmodule
package pk; typedef struct packed {int unsigned depth; logic [3:0] w; logic en;} cfg_t; localparam cfg_t DEF = '{depth: 5, w: 4'd3, en: 1}; function automatic int f(cfg_t c); return c.depth * c.w + c.en; endfunction endpackage
module h07_s #(parameter pk::cfg_t C = pk::DEF, parameter type T = logic [pk::f(C)-1:0])(input logic clk, input T d, output T q); always_ff @(posedge clk) if (C.en) q <= d + T'(C.depth); endmodule
module h07(input logic clk, input logic [20:0] a, output logic [15:0] x, output logic [20:0] y); localparam pk::cfg_t C2 = '{depth: 10, w: 2, default: 1}; h07_s u(clk, a[15:0], x); h07_s #(.C(C2)) v(clk, a, y); endmodule
module h08 #(parameter MODE = "FAST", parameter string S = "ab")(input logic clk, input logic [3:0] a, output logic [3:0] y); if (MODE == "FAST" && S == "ab") assign y = a + 1; else assign y = a; endmodule
module h09(input logic clk, input logic [7:0] rq, output logic [2:0] y, output logic v); always_comb begin y = '0; v = 1; unique0 case (1'b1) rq[7]: y = 7; rq[3] & ~rq[7]: y = 3; (rq == 8'h10): y = 4; default: v = 0; endcase end endmodule
module h10(input logic clk, rst, input logic [3:0] a, output logic [3:0] y, z); typedef enum logic [3:0] {A = 1, B = 4, C = 9} e; e s; always_ff @(posedge clk) if (rst) s <= A; else if (a[0]) s <= s.next(); else if (a[1]) s <= s.prev(2); assign y = s; assign z = s.num() + s.last(); endmodule
module h11(input logic clk, input logic [7:0] a, output logic [7:0] y, z); task t(input [7:0] i, output [7:0] o); reg [7:0] k; begin k = i ^ 8'h55; o = k + 1; end endtask always @(posedge clk) begin : p reg [7:0] v; t(a, v); y <= v; end always @(negedge clk) begin : q reg [7:0] v; t(~a, v); z <= v; end endmodule
module h12(input logic clk, input logic [7:0] a, output logic [7:0] y); always_ff @(posedge clk) begin static logic [7:0] c = 3; automatic logic [7:0] t = a; t = t + c; c = c + 1; y <= t; end endmodule
module h13(input logic clk, input logic [7:0] a, output logic [7:0] y [2][3], output logic [1:0][3:0] z [2:1]); always_ff @(posedge clk) begin foreach (y[i, j]) y[i][j] <= a + i * 3 + j; z[1] <= a; z[2] <= z[1]; end endmodule
module h14_s(input logic clk, input logic [3:0] d, output logic [3:0] q); parameter K = 1; always @(posedge clk) q <= d + K; endmodule
module h14(input logic clk, input logic [3:0] a, output logic [3:0] y, z); h14_s u(clk, a, y), v(clk, y, z); defparam v.K = 5; endmodule
module h15(input logic clk, rst, input logic [7:0] a, output logic [7:0] y, output logic ok); logic [7:0] q; always_ff @(posedge clk) q <= rst ? 0 : a; assign y = q; assert property (@(posedge clk) disable iff (rst) a |=> q == $past(a)); always_comb assert (y == q) else $error("x"); cover property (@(posedge clk) a == 3); assign ok = 1; endmodule
module h16(input logic clk, input logic \a.b , \c[0] , output logic \y+z ); always_ff @(posedge clk) \y+z <= \a.b ^ \c[0] ; endmodule
module h17(input logic a, b, c, output wire x, y, z, w, v); and #1 (x, a, b, c); nor g(y, a, b); bufif1 (z, a, b); pullup (z); xnor (w, a, b, c); not n(v, a); endmodule
primitive mx(output o, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module h18(input logic a, b, s, output wire y); mx u(y, a, b, s); endmodule
module h19_m(input logic clk, input logic [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module h19_b(input logic clk, input logic [3:0] q, output logic e); always_ff @(posedge clk) e <= q == 4'd9; endmodule
module h19(input logic clk, input logic [3:0] d, output logic [3:0] q, output logic e); h19_m u(clk, d, q); bind h19_m h19_b chk(.clk(clk), .q(q), .e()); assign e = u.chk.e; endmodule
module h20(input logic clk, input logic [3:0] a, b, output logic signed [7:0] y, z, output logic [7:0] w); assign y = $signed(a) * $signed({1'b0, b}); assign z = -a; assign w = a - b; endmodule
module h21(input logic clk, rst, input logic [31:0] d, input logic [1:0] sz, output logic [31:0] crc); function automatic logic [31:0] st(logic [31:0] c, logic [7:0] x); st = c; for (int i = 0; i < 8; i++) st = {st[30:0], 1'b0} ^ ({32{st[31] ^ x[7-i]}} & 32'h04C11DB7); endfunction always_ff @(posedge clk) if (rst) crc <= '1; else begin automatic logic [31:0] c = crc; for (int i = 0; i <= sz; i++) c = st(c, d[8*i +: 8]); crc <= c; end endmodule
module h22(input logic clk, input logic [2:0] i, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [-3:4]; always_ff @(posedge clk) begin m[int'(i) - 3] <= d; q <= m[4 - i]; end endmodule
module h23(input logic clk, input logic [11:0] a, output logic [3:0] y, output logic [11:0] z); logic [0:2][3:0] v; assign v = a; assign y = v[0]; always_comb begin z = '0; z[11 -: 4] = v[2]; z[0 +: 4] = v[1][3:0]; end endmodule
module h24(input logic clk, input logic [3:0] a, output logic [15:0] y); wire [15:0] w = 16'hABCD; wire unused = &{1'b0, a}; assign y = w >> {a[1:0], 2'b0}; endmodule
module h25(input logic clk, input logic [7:0] a, b, output logic [8:0] s, output logic [7:0] m, output logic c); assign {c, m} = a + b; assign s = a + b + 1'b1; endmodule
module h26(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [7:0] p [3]; always_ff @(posedge clk) begin p <= '{a, p[0], p[1]}; y <= p[2]; end endmodule
module h27(input logic clk, input logic [1:0] s, input logic [7:0] a, output logic [7:0] y); logic [7:0] p [4]; always_ff @(posedge clk) begin p[0:1] <= p[2:3]; p[2:3] <= '{a, a ^ 8'hff}; end assign y = p[s]; endmodule
module h28(input logic clk, input logic [5:0] a, output logic [5:0] y); let mx(x, z) = (x > z) ? x : z; assign y = mx(a, 6'd20) + mx(a[2:0], 3'd4); endmodule
module h29(input logic clk, rst_n, d, output logic q1, q2, q3); always_ff @(posedge clk, negedge rst_n) if (!rst_n) {q1, q2, q3} <= 3'b010; else {q3, q2, q1} <= {q2, q1, d}; endmodule
module h30(input logic clk, input logic s, r, input logic d, output logic q); always @(posedge clk or posedge s or posedge r) if (r) q <= 0; else if (s) q <= 1; else q <= d; endmodule
module h31(input logic clk, input logic [7:0] a, output logic [7:0] q); logic [7:0] q0 = 8'h77; initial q = 8'h12; always @(posedge clk) begin q <= #1 q0; q0 <= #2 a; end endmodule
module h32(input logic clk, input logic [3:0] a, output logic [3:0] y); supply1 v; supply0 [3:0] g; tri1 t; assign y = v ? a ^ {4{t}} : g; endmodule
module h33(input logic clk, input logic [7:0] a, output logic [7:0] y); always_comb begin y = a; do begin y = y >> 1; end while (0); repeat (3) y = {y[6:0], y[7]}; end endmodule
module h34(input logic clk, input logic [7:0] a, b, output logic y, z, w); assign y = a[3:0] == b[7:4] ? a > b : a[0] <-> b[0]; assign z = a[1] -> b[2]; assign w = a === b; endmodule
module h35(input logic clk, input logic [63:0] a, input logic [5:0] n, output logic [63:0] y, output logic [127:0] z); assign y = (a << n) | (a >> (64 - n)); assign z = {64'b0, a} << n; endmodule
