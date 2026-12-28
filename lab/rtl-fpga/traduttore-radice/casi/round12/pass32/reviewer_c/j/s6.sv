module t(input clk, input [31:0] a, b, input [7:0] d, output logic [7:0] q); wire [31:0] p = a + b; always_ff @(posedge clk) if (p[31:12] == 20'habcde) q <= d; else q <= d + 1; endmodule
