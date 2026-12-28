module lm1(input clk, input en, input logic [7:0] e = 8'd211, output logic [7:0] q); always_ff @(negedge clk) if (e[0]) q <= q + 1; endmodule
module wm2(input clk, input en, input logic [7:0] e, output logic [7:0] q); lm1 u(.clk, .en, .e(e), .q(q)); endmodule
module wm3(input clk, input en, input logic [7:0] e, output logic [7:0] q); wm2 u(.clk, .en, .e(e), .q(q)); endmodule
module lm5(input clk, input en, input logic [7:0] e, output logic [7:0] q = 8'd91); always_latch if (en) q = e; endmodule
module wm6(input clk, input en, input logic [7:0] e = 8'd92, output logic [7:0] q); lm5 u(.clk, .en, .e(e), .q(q)); endmodule
module t(input clk, input en, input logic [7:0] a, output [23:0] o); logic [7:0] v4; wm3 uv4(.clk, .en, .e(a), .q(v4));
logic [7:0] v7 = 8'd80; wm6 uv7(.clk, .en, .e(v4), .q(v7));
logic [7:0] x8 = v4; always_ff @(posedge clk) x8 <= x8 + a;
assign o = {v4, v7, x8}; endmodule
