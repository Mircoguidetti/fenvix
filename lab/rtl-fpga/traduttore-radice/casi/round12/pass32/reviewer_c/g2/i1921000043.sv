module s0(input clk, input en, input logic [0:0] e, output logic [0:0] q); always_ff @(posedge clk) q <= e; endmodule
module s1(input clk, input en, input logic [0:0] e, output logic [0:0] q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input clk2, input en, input [0:0] a, output [5:0] o); logic [0:0] r0 = 1'd1;
initial r0 = 1'd0;
always_ff @(posedge clk2) r0 <= a;
logic [0:0] r1 = 1'd0;
always_ff @(posedge clk2) if (en) r1 <= a ^ r1;
logic [0:0] w0 = 1'd0;
s0 u0(.clk(clk), .en(en), .e(a), .q(w0));
logic [0:0] y0; always_ff @(posedge r1[0]) y0 <= y0 + 1;
logic [0:0] w1;
s1 u1(.clk(clk), .en(en), .e(y0), .q(w1));
logic [0:0] y1; always_ff @(posedge r1[0]) y1 <= y1 + 1;
assign o = {r0, r1, w0, y0, w1, y1}; endmodule
