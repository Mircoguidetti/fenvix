module s0(input clk, input en, input logic [2:0] e, output logic [2:0] q); logic [2:0] k; initial k = 3'd4; always_ff @(posedge clk) if (e[0]) k <= ~k; assign q = k; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [5:0] o); logic [2:0] r0 = 3'd7 ^ 3'(6);
always_ff @(posedge clk2) if (en) r0 <= a ^ r0;
logic [2:0] w0;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
assign o = {r0, w0}; endmodule
