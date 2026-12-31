
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_comb case (a[7:0]) inside [0:15]: y = 1; 16, 17: y = 2; 8'b1???_0000: y = 3; default: y = 0; endcase
endmodule
