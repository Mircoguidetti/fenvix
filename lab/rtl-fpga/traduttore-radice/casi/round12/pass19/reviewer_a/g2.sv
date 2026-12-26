module t_h1(input clk, input [7:0] a, input i, input [1:0] j, output logic [7:0] y0,y1,y2,z0,z1,z2);
  logic [7:0] m [2][3]; always_ff @(posedge clk) m[i][j] <= a; assign {y0,y1,y2,z0,z1,z2} = {m[0][0],m[0][1],m[0][2],m[1][0],m[1][1],m[1][2]};
endmodule
module t_h2(input clk, input [7:0] a, input i, input [1:0] j, output logic [7:0] y0,y1,y2,z0,z1,z2);
  logic [7:0] m [2][3]; always_ff @(posedge clk) begin m[~i][2] <= a; end assign {y0,y1,y2,z0,z1,z2} = {m[0][0],m[0][1],m[0][2],m[1][0],m[1][1],m[1][2]};
endmodule
module t_h3(input clk, input [7:0] a, input i, input [1:0] j, output logic [7:0] y0,y1,y2,z0,z1,z2);
  logic [7:0] m [2][3]; always_ff @(posedge clk) begin m[i][j] <= a; m[~i][2] <= m[i][0]; end assign {y0,y1,y2,z0,z1,z2} = {m[0][0],m[0][1],m[0][2],m[1][0],m[1][1],m[1][2]};
endmodule
module t_h4(input clk, input [7:0] a, input i, input [1:0] j, output logic [7:0] y0,y1,y2,z0,z1,z2);
  logic [7:0] m [2][3]; always_ff @(posedge clk) begin m[i][j] <= a; m[!i][2] <= m[i][0]; end assign {y0,y1,y2,z0,z1,z2} = {m[0][0],m[0][1],m[0][2],m[1][0],m[1][1],m[1][2]};
endmodule
