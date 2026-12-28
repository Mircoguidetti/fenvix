module s0(input clk, input en, input logic [7:0] e, output logic [7:0] q); always_latch if (en) q = e; endmodule
module s1(input clk, input en, input logic [7:0] e, output logic [7:0] q); assign q = e; endmodule
module t(input clk, input clk2, input en, input [7:0] a, output [31:0] o); logic [7:0] r0;
initial r0 <= 8'd99;
always_ff @(posedge clk2) if (en) r0 <= a ^ r0;
logic [7:0] w0;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [7:0] x0 = w0; always_ff @(posedge clk) x0 <= x0 ^ a;
logic [7:0] w1;
s1 u1(.clk(clk), .en(en), .e(x0), .q(w1));
assign o = {r0, w0, x0, w1}; endmodule
