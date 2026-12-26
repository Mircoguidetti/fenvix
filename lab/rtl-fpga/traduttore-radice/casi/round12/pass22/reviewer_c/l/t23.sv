module t23(input clk, input [7:0] a, output logic [7:0] y); initial y = 8'h33; always @(posedge clk) y <= y ^ a; endmodule
