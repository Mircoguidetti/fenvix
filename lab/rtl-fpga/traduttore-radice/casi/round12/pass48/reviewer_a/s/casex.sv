
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always @* casex (a[3:0]) 4'b1xxx: y = 3; 4'bx1xx: y = 2; default: y = 0; endcase
endmodule
