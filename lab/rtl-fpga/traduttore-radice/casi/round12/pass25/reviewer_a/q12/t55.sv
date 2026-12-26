
module t55(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; property p; @(posedge clk) c |=> n[0]; endproperty assert property (p); always_ff @(posedge clk) q <= a; always_ff @(posedge clk) w <= a; assign y = q; assign e = w;
endmodule
