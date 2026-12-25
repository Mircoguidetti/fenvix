module id(input [7:0] a, output [7:0] y); assign y = a ^ 8'h3c; endmodule
module nn_inst_array_slice(input clk, input [7:0] a, output [7:0] q, r); wire [7:0] i[0:3], o[0:3]; for (genvar k = 0; k < 4; k++) assign i[k] = a + k * 3; id u[0:1](i[2:3], o[0:1]); id v[0:1](i[0:1], o[2:3]); assign q = o[0] - o[1]; assign r = o[2] - o[3]; endmodule
