module t_e(input clk, input [3:0] a, output o); localparam logic [3:0] X = 4'bxxxx; assign o = (a & X) == 0; endmodule
