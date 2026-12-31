
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
wire n1, n2; nand g1(n1, a[0], b[0]); not (n2, n1); xor #0 (y[0], n1, a[1]); assign y[31:1] = {31{n2}};
endmodule
