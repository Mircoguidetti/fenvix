module t(input clk, input [15:0] a, b, output logic hit); initial hit = 1; always @* hit = {a, b} == 32'h4000_1000; endmodule
