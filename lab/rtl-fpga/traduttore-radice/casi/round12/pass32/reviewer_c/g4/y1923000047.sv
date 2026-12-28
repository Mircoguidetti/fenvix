module lm1(input clk, input en, input logic [7:0] e, output logic [7:0] q); always_latch if (en) q = e; endmodule
module wm2(input clk, input en, input logic [7:0] e, output logic [7:0] q); lm1 u(.clk, .en, .e(e), .q(q)); endmodule
module wm3(input clk, input en, input logic [7:0] e = 8'd189, output logic [7:0] q); wm2 u(.clk, .en, .e(e), .q(q)); endmodule
module wm4(input clk, input en, input logic [7:0] e, output logic [7:0] q); logic [7:0] x; wm3 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module wm5(input clk, input en, input logic [7:0] e, output logic [7:0] q); wm4 u(.clk, .en, .e(e), .q(q)); endmodule
interface iv6; logic [7:0] s = 8'd241; endinterface
module lm7(input clk, input en, input logic [7:0] e, output logic [7:0] q); initial q = 8'd127; always_ff @(posedge clk) if (en) q <= e; endmodule
module lm10(input clk, input en, input logic [7:0] e, output logic [7:0] q); initial q = 8'd176; always_ff @(posedge clk) if (en) q <= e; endmodule
module t(input clk, input en, input logic [7:0] a, output [55:0] o); iv6 v6(); wm5 uv6(.clk, .en, .e(a), .q(v6.s));
logic [1:0][7:0] v8; for (genvar g = 0; g < 2; g++) begin : Gv8 logic [7:0] z; lm7 u(.clk, .en, .e(a), .q(z)); assign v8[g] = z; end
logic [7:0] x9 = v6.s; always_ff @(posedge clk) x9 <= x9 + a;
struct packed {logic [7:0] x, y;} v11; lm10 uv11(.clk, .en, .e(a), .q(v11.x)); lm10 wv11(.clk, .en, .e(a), .q(v11.y));
logic [7:0] x12; always_ff @(negedge v8[1]) x12 <= x12 + 1;
assign o = {v6.s, v8[0], v8[1], x9, v11.x, v11.y, x12}; endmodule
