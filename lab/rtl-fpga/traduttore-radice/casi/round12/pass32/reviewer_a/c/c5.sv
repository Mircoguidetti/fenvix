// c5 struct of arrays, partly
module s(input [7:0] a, output [7:0] q); assign q = 8'd7; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output reg [7:0] r); typedef struct packed {logic [7:0] x, z;} st; st m [0:1] = '{16'h0102, 16'h0304}; s u(a, m[0].x); initial r = m[0].x; assign y = m[1].z; endmodule
