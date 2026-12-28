module s0(input clk, input en, input logic [2:0] e = 3'd6, output logic [2:0] q); logic [2:0] k; initial k = 3'd6; always_ff @(posedge clk) if (e[0]) k <= ~k; assign q = k; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [8:0] o); logic [2:0] r0;
initial r0 <= 3'd1;
always_ff @(negedge clk) r0 <= ~r0;
logic [2:0] w0 = 3'd6;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [2:0] y0; always_ff @(posedge r0[0]) y0 <= y0 + 1;
assign o = {r0, w0, y0}; endmodule
