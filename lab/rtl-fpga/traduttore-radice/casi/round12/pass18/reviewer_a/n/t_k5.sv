module t_k5(input clk, input [7:0] a, output [7:0] o); wire [19:0] m = {12'hfff, a}; wire [4:0] n = 18; assign o = ~m[n +: 4]; endmodule
