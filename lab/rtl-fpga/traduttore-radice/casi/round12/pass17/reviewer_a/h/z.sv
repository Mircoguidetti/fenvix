module t_1(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; logic en = 1; always @* begin v = 3; if (en) v = 4; end assign y = v; endmodule
module t_2(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m [2] = '{9, 8}; always @* m[0] = 3; assign y = m[0]; endmodule
module t_3(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; always @(*) v[3:0] = 4'h3; assign y = v; endmodule
module t_4(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; task tk; v = 3; endtask always @* tk; assign y = v; endmodule
module t_5(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; wire en = 1; always @* if (en) v = 3; assign y = v; endmodule
module t_6(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; reg [1:0] mode; initial mode = 2; always @* case (mode) 2: v = 3; default: v = 1; endcase assign y = v; endmodule
module t_7(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; reg [1:0] mode = 2; always @* case (mode) 2: v = 3; default: v = 1; endcase assign y = v; endmodule
