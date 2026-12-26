module _s(input clk, input logic e = 1'b1, output logic o); assign o = e; endmodule
module _s8(input clk, input logic [7:0] e = 8'hA5, output logic [7:0] o); assign o = e; endmodule
module _r8(input clk, input logic [7:0] e = 8'hA5, output logic [7:0] o); always_ff @(posedge clk) o <= e; endmodule
module b1(input clk, d, output logic o); logic q; always_ff @(posedge clk) q <= d; _s s(clk, q, o); endmodule
module b2(input clk, input [7:0] d, output logic [7:0] o); logic [15:0] q; always_ff @(posedge clk) q <= {d,d}; _s8 s(clk, q[11:4], o); endmodule
module b3(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q[2]; always_ff @(posedge clk) begin q[0] <= d; q[1] <= q[0]; end _s8 s(clk, q[1], o); endmodule
module b4(input clk, input [7:0] d, output logic [7:0] o); struct packed {logic [7:0] a, b;} q; always_ff @(posedge clk) begin q <= {q.b, d}; end _s8 s(clk, q.a, o); endmodule
module _m(input clk, input logic [7:0] e = 8'h11, output logic [7:0] o); _s8 s(clk, e, o); endmodule
module b5(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q; always_ff @(posedge clk) q <= d; _m s(clk, q, o); endmodule
module b6(input clk, input [7:0] d, output logic [15:0] o); logic [7:0] q; always_ff @(posedge clk) q <= d; _s8 s[2](clk, q, o); endmodule
module b7(input clk, input [7:0] d, output logic [15:0] o); logic [15:0] q; always_ff @(posedge clk) q <= {q[7:0], d}; _s8 s[2](clk, q, o); endmodule
module b8(input clk, input [7:0] d, output logic [15:0] o); for (genvar g = 0; g < 2; g++) begin : gg logic [7:0] q; always_ff @(posedge clk) q <= d + g; _s8 s(clk, q, o[8*g +: 8]); end endmodule
interface _if(input clk, input logic [7:0] e = 8'h3C); logic [7:0] z; assign z = e; endinterface
module b9(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q; always_ff @(posedge clk) q <= d; _if i(clk, q); assign o = i.z; endmodule
module _p #(parameter V = 7)(input clk, input logic [7:0] e = V, output logic [7:0] o); assign o = e + V; endmodule
module b10(input clk, input [7:0] d, output logic [7:0] o, p); logic [7:0] q, r; always_ff @(posedge clk) begin q <= d; r <= q; end _p #(0) s(clk, q, o); _p #(9) t(clk, r, p); endmodule
module b11(input clk, g, input [7:0] d, output logic [7:0] o); logic [7:0] q; always_latch if (g) q = d; _s8 s(clk, q, o); endmodule
module b12(input clk, g, input [7:0] d, output logic [7:0] o); logic [7:0] q = 3; always_ff @(posedge clk) if (g) q <= d; _s8 s(clk, q, o); endmodule
module _c(input clk, input logic c = 1'b1, input d, output logic o); always_ff @(posedge c) o <= ~o; endmodule
module b13(input clk, d, output logic o); logic q; always_ff @(posedge clk) q <= d; _c s(clk, q, d, o); endmodule
module _n(input clk, input logic c = 1'b1, input d, output logic o); always_ff @(posedge clk or negedge c) if (!c) o <= 1; else o <= d; endmodule
module b14(input clk, d, output logic o); logic q; always_ff @(posedge clk) q <= d; _n s(clk, q, d, o); endmodule
module _b(input clk, input logic [7:0] e = 8'hA5, output logic [7:0] z); assign z = e; endmodule
module _t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q; always_ff @(posedge clk) q <= d; assign o = q; endmodule
bind _t _b bb(clk, q, );
module b15(input clk, input [7:0] d, output logic [7:0] o); _t t(clk, d, o); endmodule
module b16(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q; always_ff @(posedge clk) q <= q + d; _r8 s(clk, q, o); endmodule
module b17(input clk, input [7:0] d, output logic [7:0] o, p); logic [7:0] q; always_ff @(posedge clk) q <= q ^ d; _r8 s(clk, .e(q), .o(o)); _r8 t(.clk(clk), .o(p)); endmodule
module _w(input clk, input wire [7:0] e = 8'hA5, output logic [7:0] o); assign o = e; endmodule
module b18(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q; always_ff @(posedge clk) q <= d; _w s(clk, q, o); endmodule
typedef struct packed {logic [3:0] a, b;} pt;
module _st(input clk, input pt e = '{a: 5, b: 6}, output logic [7:0] o); assign o = e; endmodule
module b19(input clk, input [7:0] d, output logic [7:0] o); pt q; always_ff @(posedge clk) q <= d; _st s(clk, q, o); endmodule
module _ar(input clk, input logic [7:0] e [2] = '{5, 6}, output logic [7:0] o); assign o = e[0] ^ e[1]; endmodule
module b20(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q [2]; always_ff @(posedge clk) q <= '{d, q[0]}; _ar s(clk, q, o); endmodule
module b21(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q; initial q[3:0] = 9; always_ff @(posedge clk) q <= d; _s8 s(clk, q, o); endmodule
module b22(input clk, input [7:0] d, output logic [7:0] o); wire [7:0] q; _r8 a(clk, d, q); _s8 s(clk, q, o); endmodule
module b23(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q; always_ff @(posedge clk) q <= d; _s8 s(.clk, .e(q + 8'd0), .o); endmodule
module b24(input clk, input [7:0] d, output logic [7:0] o); logic [3:0] q, r; always_ff @(posedge clk) begin q <= d; r <= q; end _s8 s(.clk, .e({q, r}), .o); endmodule
