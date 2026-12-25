module t(input clk, input [31:0] a, b, output logic hit); initial hit = 1; always @* hit = a + b == 32'h1234_5678; endmodule
