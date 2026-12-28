module s0(input clk, input en, input logic [0:0] e = 1'd1, output logic [0:0] q); logic [0:0] k = e; always_ff @(posedge clk) k <= k + 1; assign q = k ^ e; endmodule
module t(input clk, input clk2, input en, input [0:0] a, output [2:0] o); logic [0:0] r0;
initial r0 = 1'd0;
always_ff @(posedge clk2) r0 <= a ^ r0;
logic [0:0] w0;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [0:0] y0; always_ff @(posedge w0[0]) y0 <= y0 + 1;
assign o = {r0, w0, y0}; endmodule
