module t(input clk, input signed [15:0] a, b, input [7:0] d, output logic [7:0] q); wire signed [31:0] p = a * b; always_ff @(posedge clk) if (p == 32'sh40000000) q <= d; else q <= d + 1; endmodule
