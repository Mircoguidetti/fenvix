module t_e1(input clk, output logic [7:0] o); wire [79:0] x = '1; wire [7:0] y = 78; assign o = x[y+:8]; endmodule
module t_e2(input clk, output logic [7:0] o); wire [79:0] x = '1; assign o = x[78+:8]; endmodule
module t_e3(input clk, input [79:0] x, output logic [7:0] o); wire [7:0] y = 78; assign o = x[y+:8]; endmodule
module t_e4(input clk, input [79:0] x, output logic [7:0] o); assign o = x[78+:8]; endmodule
module t_e5(input clk, input [79:0] x, output logic [7:0] o); assign o = x[85:78]; endmodule
module t_e6(input clk, input [2:0] i, output logic [7:0] o); localparam [79:0] X = '1; assign o = X[{4'd9,i}+:8]; endmodule
module t_e7(input clk, input [2:0] i, output logic [7:0] o); wire [79:0] X = '1; assign o = X[{4'd9,i}+:8]; endmodule
module t_e8(input clk, input [2:0] i, output logic [7:0] o); wire [19:0] X = '1; wire [4:0] y = 17; assign o = X[y+:8]; endmodule
module t_e9(input clk, input [2:0] i, output logic [7:0] o); wire [59:0] X = '1; wire [5:0] y = 57; assign o = X[y+:8]; endmodule
module t_ea(input clk, input [79:0] a, output logic [7:0] o); logic [79:0] x; always_ff @(posedge clk) x <= a; wire [7:0] y = 78; assign o = x[y+:8]; endmodule
