module ic(input [7:0] a, input c, output [7:0] y); assign y = c ? a + 8'd1 : ~a; endmodule
module nn_inst_array_unpacked(input clk, input [7:0] a, input c, output [7:0] q, r); wire [7:0] i[3:0], o[3:0]; for (genvar k = 0; k < 4; k++) assign i[k] = a + k * 3; ic u[3:0](i, c, o); assign q = o[0] ^ o[1]; assign r = o[2] - o[3]; endmodule
