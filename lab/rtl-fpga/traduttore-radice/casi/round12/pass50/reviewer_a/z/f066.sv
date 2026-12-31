module t(input clk, input [7:0] a, output logic [7:0] y);
 localparam real F = 2.5; localparam int K = int'(F * 4); assign y = a + K;
endmodule
