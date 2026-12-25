module ia(input [3:0] a, input c, output [3:0] y); assign y = c ? a + 4'd1 : ~a; endmodule
module nn_inst_array(input clk, input [15:0] a, input [3:0] c, output [15:0] q); ia u[3:0](a, c, q); endmodule
