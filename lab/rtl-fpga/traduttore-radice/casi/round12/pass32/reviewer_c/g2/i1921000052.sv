module s0(input clk, input en, input logic [2:0] e, output logic [2:0] q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [8:0] o); logic [2:0] r0;
always_ff @(posedge clk) r0 <= a;
logic [2:0] w0;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [2:0] y0; always_ff @(posedge w0[0]) y0 <= y0 + 1;
assign o = {r0, w0, y0}; endmodule
