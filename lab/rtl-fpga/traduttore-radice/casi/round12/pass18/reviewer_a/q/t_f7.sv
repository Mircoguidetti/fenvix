module t_f7(input clk, input [7:0] a, output [15:0] o); wire [5:0] k1 = 33; wire [31:0] k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = {k5[k1], k3[k1 +: 4]}; endmodule
