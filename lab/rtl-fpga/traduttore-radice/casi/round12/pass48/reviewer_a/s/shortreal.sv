
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
localparam real R = 3.7; localparam int K = int'(R * 2); assign y = a + K;
endmodule
