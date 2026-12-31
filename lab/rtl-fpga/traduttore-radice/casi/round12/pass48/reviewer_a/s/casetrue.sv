
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_comb case (1'b1) a[0]: y = 1; a[1]: y = 2; a[2] & b[0]: y = 3; default: y = 4; endcase
endmodule
