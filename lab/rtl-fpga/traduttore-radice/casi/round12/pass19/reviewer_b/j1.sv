module t_zs #(parameter string MODE = "zero")(input clk, input [3:0] a, output [3:0] y1, e1); if (MODE == "zero") assign y1 = 0; else assign y1 = a; assign e1 = 0; endmodule
module t_zs2 #(parameter MODE = "zero")(input clk, input [3:0] a, output [3:0] y1, e1); if (MODE == "zero") assign y1 = 0; else assign y1 = a; assign e1 = 0; endmodule
