//--- h1
module t(input clk, input [7:0] d, output logic [7:0] o); typedef union packed {logic [7:0] b; struct packed {logic [3:0] h, l;} n;} u_t; u_t u; always_ff @(posedge clk) begin u.n.h <= d[3:0]; u.n.l <= u.b[7:4]; end assign o = u.b; endmodule
//--- h2
module c #(parameter type T = logic [3:0]) (input clk, input T d, output T q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [7:0] d, output logic [7:0] o); typedef struct packed {logic [2:0] a; logic [4:0] b;} s; c #(.T(s)) u(.clk, .d(d), .q(o)); endmodule
//--- h3
module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] sh [4]; always_ff @(posedge clk) begin sh[0] <= d; sh[1:3] <= sh[0:2]; end assign o = sh[3]; endmodule
//--- h4
module t(input clk, input [7:0] d, output logic [7:0] o); logic [3:0][7:0] sh; always_ff @(posedge clk) sh <= {sh[2:0], d}; assign o = sh[3] ^ sh[1:0][1]; endmodule
//--- h5
module t(input clk, rst_n, input [7:0] d, output logic [7:0] o); logic [7:0] m [4][2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '{default: '0}; else m[d[1:0]][d[2]] <= d; assign o = m[d[4:3]][d[5]]; endmodule
//--- h6
module t(input clk, input [7:0] d, output logic [7:0] o); task automatic add(input [7:0] x, inout [7:0] y, output logic z); y = y + x; z = ^y; endtask logic z; logic [7:0] n; always_comb begin n = o; add(d, n, z); if (z) add(8'd3, n, z); end always_ff @(posedge clk) o <= n; endmodule
//--- h7
module t(input clk, input [15:0] d, output logic [7:0] o); genvar g; wire [16:0] c; assign c[0] = 0; for (g = 0; g < 16; g = g + 1) begin : a assign c[g+1] = c[g] & d[g] | d[g] ^ c[g]; end always @(posedge clk) o <= c[16:9]; endmodule
//--- h8
module m #(parameter A = 4, D = 8) (input clk, we, input [A-1:0] wa, ra, input [D-1:0] wd, output reg [D-1:0] rd); (* ram_style = "block" *) reg [D-1:0] r [(1<<A)-1:0]; always @(posedge clk) begin if (we) r[wa] <= wd; rd <= r[ra]; end endmodule
module t(input clk, we, input [3:0] wa, ra, input [31:0] wd, output [31:0] rd); generate genvar i; for (i = 0; i < 4; i = i + 1) m #(.D(8)) u(clk, we & wa[i], wa, ra, wd[8*i +: 8], rd[8*i +: 8]); endgenerate endmodule
//--- h9
module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q[$]; always_ff @(posedge clk) o <= d; endmodule
//--- h10
module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] a, b; always_ff @(posedge clk) {a, b} <= {b, d}; always_comb {>>{o}} = a ^ b; endmodule
//--- h11
module s(input clk, input [7:0] d); logic [7:0] q; always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [7:0] d, output logic [7:0] o); s u(clk, d); assign o = u.q; endmodule
//--- h12
module t(input clk, input [7:0] d, output logic [7:0] o, p); always_ff @(posedge clk) begin o <= d; o[3:0] <= p[7:4]; if (d[0]) o[d[3:1]] <= 1; end always_ff @(posedge clk) begin p++; if (d == 3) p <= 0; end endmodule
//--- h13
module t(input clk, input [7:0] d, output logic [7:0] o); always_ff @(posedge clk) begin o += d; o ^= 8'h55; end endmodule
//--- h14
module t(input clk, input [7:0] d, output logic [7:0] o); always_ff @(posedge clk) priority case (1'b1) d[0]: o <= 1; d[1]: o <= 2; d[2]: o <= 4; default: o <= o; endcase endmodule
//--- h15
module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] n; always_comb begin n = 0; foreach (d[i]) n[7-i] = d[i]; end always_ff @(posedge clk) o <= n; endmodule
//--- h16
module t(input clk, input [7:0] d, output logic [7:0] o); logic [1:0][3:0] a [2]; always_ff @(posedge clk) begin a[d[0]][d[1]] <= d[7:4]; end assign o = {a[0][1], a[1][0]}; endmodule
//--- h17
module t(input clk, input [7:0] d, output logic [7:0] o); let mx(a, b) = a > b ? a : b; always_ff @(posedge clk) o <= mx(o, d); endmodule
//--- h18
module t(input clk, input [7:0] d, output logic [7:0] o); parameter int T [4] = '{3, 5, 7, 11}; always_ff @(posedge clk) o <= T[d[1:0]] * d; endmodule
//--- h19
module t(input clk, input [7:0] d, output logic [7:0] o); always_ff @(posedge clk) begin if (d[0]) begin for (int i = 0; i < 8; i++) begin if (!d[i]) break; o[i] <= d[7-i]; end end end endmodule
//--- h20
module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] r [2]; always_ff @(posedge clk) begin r <= '{d, r[0]}; end assign o = r[1]; endmodule
//--- h21
module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] a [2], b [2]; assign b = a; always_ff @(posedge clk) a[d[0]] <= d; assign o = b[0] + b[1]; endmodule
//--- h22
module t(input clk, input [7:0] d, output logic [7:0] o); typedef enum {A, B, C} e; e s, n; always_ff @(posedge clk) s <= n; always_comb begin n = s; case (s) A: n = d[0] ? B : A; B: if (d[1]) n = C; C: n = A; endcase end assign o = {s == C, 7'(s)}; endmodule
