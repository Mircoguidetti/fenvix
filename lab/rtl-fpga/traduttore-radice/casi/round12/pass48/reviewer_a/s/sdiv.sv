
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
assign y = b == 0 ? '1 : $signed(a) / $signed(b);
endmodule
