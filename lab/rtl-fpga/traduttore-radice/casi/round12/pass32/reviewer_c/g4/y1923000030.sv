module lm1(input clk, input en, input logic [1:0] e = 2'd3, output logic [1:0] q); initial q = 2'd1; always_ff @(posedge clk) if (en) q <= e; endmodule
module lm4(input clk, input en, input logic [1:0] e, output logic [1:0] q); always_ff @(posedge clk) q <= e; endmodule
module wm5(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] x; lm4 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module wm6(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] x = 2'd1; wm5 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module wm7(input clk, input en, input logic [1:0] e, output logic [1:0] q); logic [1:0] x; wm6 u(.clk, .en, .e(e), .q(x)); assign q = x; endmodule
module lm10(input clk, input en, input logic [1:0] e, output logic [1:0] q); initial q = 2'd2; always_ff @(posedge clk) if (en) q <= e; endmodule
module wm11(input clk, input en, input logic [1:0] e, output logic [1:0] q); lm10 u(.clk, .en, .e(e), .q(q)); endmodule
module lm13(input clk, input en, input logic [1:0] e, output logic [1:0] q = 2'd3); always_latch if (en) q = e; endmodule
module t(input clk, input en, input logic [1:0] a, output [17:0] o); logic [1:0] v2 = 2'd2; lm1 uv2(.clk, .en, .e(a), .q(v2));
logic [1:0] x3 = v2; always_ff @(posedge clk) x3 <= x3 + a;
struct packed {logic [1:0] x, y;} v8 = {2'd2, 2'd2}; wm7 uv8(.clk, .en, .e(a), .q(v8.x)); wm7 wv8(.clk, .en, .e(v2), .q(v8.y));
logic [1:0] x9; always_ff @(posedge v8.y[0]) x9 <= x9 + 1;
logic [1:0][1:0] v12; for (genvar g = 0; g < 2; g++) begin : Gv12 logic [1:0] z; wm11 u(.clk, .en, .e(v8.x), .q(z)); assign v12[g] = z; end
logic [1:0][1:0] v14; lm13 uv14[1:0](.clk, .en, .e({v8.x, a}), .q(v14));
assign o = {v2, x3, v8.x, v8.y, x9, v12[0], v12[1], v14[0], v14[1]}; endmodule
