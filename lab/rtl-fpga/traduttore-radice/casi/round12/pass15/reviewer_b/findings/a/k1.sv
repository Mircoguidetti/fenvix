module t_z1(input clk, input [7:0] d, input [2:0] r, output [7:0] y, z); pwi #(8) u(clk, d, r, y); pwi #(0) v(clk, d, r, z); endmodule //SIM r=0,d=5,clk=0;clk=1;clk=0;clk=1 -> y,z
module pwi #(parameter P=0)(input clk, input [7:0] d, input [2:0] r, output [7:0] y); logic [7:0] m [8] = '{default:0}; always_ff @(posedge clk) m[P] <= d; assign y = m[r]; endmodule
