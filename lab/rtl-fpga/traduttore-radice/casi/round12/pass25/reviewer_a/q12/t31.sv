
module t31(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] l, w; always_latch if (c) l <= a; always @* if (c) w = a; assign y = l; assign e = w;
endmodule
