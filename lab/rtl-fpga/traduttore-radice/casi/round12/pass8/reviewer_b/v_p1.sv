module t(input clk, input [5:0] n, output [63:0] y, output logic [63:0] z); assign y = 2**n; always @(posedge clk) z <= 64'd2**n - 64'd1; endmodule
