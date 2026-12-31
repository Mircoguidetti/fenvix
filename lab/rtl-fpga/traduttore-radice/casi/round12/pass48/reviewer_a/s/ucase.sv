
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_comb begin y = 'x; unique case (i) 0: y = a; 1: y = b; default: y = a ^ b; endcase end
endmodule
