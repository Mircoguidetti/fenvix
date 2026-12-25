module sub_ap(input [7:0] x [0:3], input [1:0] i, output [7:0] y [3:0]); assign y[3] = x[0]; assign y[2] = x[i]; assign y[1] = x[2]; assign y[0] = x[3] ^ x[1]; endmodule
module a_port(input clk, input [7:0] x [0:3], input [1:0] i, output [7:0] y [0:3]); sub_ap u(x, i, y); endmodule
