module t_sensm(input clk, input [7:0] a, b, output reg [7:0] o); always @(a) o = a + b; endmodule
