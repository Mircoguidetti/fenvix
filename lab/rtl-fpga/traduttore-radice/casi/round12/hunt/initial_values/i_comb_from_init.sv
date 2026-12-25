module i_comb_from_init(input clk, input [3:0] d, output [3:0] y); logic [3:0] k; initial k = 4'd9; assign y = d ^ k; endmodule
