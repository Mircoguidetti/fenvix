
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
module in_(input logic [31:0] x, output logic [31:0] z); assign z = x + 1; endmodule in_ u(a, y);
endmodule
