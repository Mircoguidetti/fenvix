module s0(input clk, input en, input logic [2:0] e, output logic [2:0] q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [5:0] o); logic [2:0] r0 = 3'd2 ^ 3'(0);
always_ff @(negedge clk) r0 <= a ^ r0;
logic [2:0] w0;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
assign o = {r0, w0}; endmodule
