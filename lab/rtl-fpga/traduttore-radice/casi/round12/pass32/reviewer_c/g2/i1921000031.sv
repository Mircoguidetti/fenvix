module s0(input clk, input en, input logic [2:0] e = 3'd5, output logic [2:0] q); logic [2:0] k; initial k = 3'd6; always_ff @(posedge clk) if (e[0]) k <= ~k; assign q = k; endmodule
module s1(input clk, input en, input logic [2:0] e = 3'd2, output logic [2:0] q); logic [2:0] k = 3'd2; always_ff @(posedge clk) k <= k + e; assign q = k; endmodule
module s2(input clk, input en, input logic [2:0] e, output logic [2:0] q); assign q = e; endmodule
module t(input clk, input clk2, input en, input [2:0] a, output [23:0] o); logic [2:0] r0 = 3'd3;
initial r0 = 3'd1;
always_ff @(negedge clk) r0 <= a;
logic [2:0] r1;
always_ff @(negedge clk) r1 <= r1 + 1;
logic [2:0] r2;
initial r2 = 3'd5;
always_ff @(negedge clk) r2 <= a ^ r2;
logic [2:0] w0;
s0 u0(.clk(clk), .en(en), .e(r0), .q(w0));
logic [2:0] z0; always_latch if (en) z0 = w0;
logic [2:0] w1 = 3'd7;
s1 u1(.clk(clk), .en(en), .e(a), .q(w1));
logic [2:0] y1; always_ff @(posedge r2[0]) y1 <= y1 + 1;
logic [2:0] w2;
s2 u2(.clk(clk), .en(en), .e(w1), .q(w2));
assign o = {r0, r1, r2, w0, z0, w1, y1, w2}; endmodule
