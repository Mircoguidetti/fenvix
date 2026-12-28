module s0(input clk, input en, input logic [0:0] e, output logic [0:0] q); logic [0:0] k = 1'd0; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module s1(input clk, input en, input logic [0:0] e = 1'd0, output logic [0:0] q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input clk2, input en, input [0:0] a, output [5:0] o); logic [0:0] r0 = 1'd0;
initial r0 = 1'd1;
always_ff @(posedge clk2) if (en) r0 <= a;
logic [0:0] r1;
initial r1 = 1'd1;
always_ff @(posedge clk2) r1 <= a;
logic [0:0] r2;
always_ff @(posedge clk) if (en) r2 <= r2 + 1;
logic [0:0] w0 = 1'd0;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [0:0] w1;
s1 u1(.clk(clk), .en(en), .e(w0), .q(w1));
logic [0:0] y1; always_ff @(posedge w1[0]) y1 <= y1 + 1;
assign o = {r0, r1, r2, w0, w1, y1}; endmodule
