
module t54(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; assert property (@(posedge clk) disable iff (rst) c |-> 1) else q <= 0; always_ff @(posedge clk) w <= 0; assign y = 0; assign e = w;
endmodule
