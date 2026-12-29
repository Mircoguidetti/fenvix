module t(input clk, input [3:0] a, output logic [3:0] y); real r; always_comb r = a; assign y = a; endmodule
