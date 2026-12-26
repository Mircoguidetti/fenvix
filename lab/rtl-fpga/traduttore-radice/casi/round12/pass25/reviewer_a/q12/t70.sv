
module t70(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [7:0] l1, l2; always_latch if (!clk) l1 = a; always_latch if (clk) l2 = l1; assign y = l2; assign e = l2;
endmodule
