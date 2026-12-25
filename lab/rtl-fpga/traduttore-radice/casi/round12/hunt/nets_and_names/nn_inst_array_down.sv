module ib(input [3:0] a, input c, output [3:0] y); assign y = c ? a + 4'd1 : ~a; endmodule
module nn_inst_array_down(input clk, input [15:0] a, input [0:3] c, output [15:0] q); ib u[0:3](.a(a), .c(c), .y(q)); endmodule
