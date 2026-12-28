module t(input clk, input [31:0] a, b, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (a / b == 32'd77) q <= d; else q <= d + 1; endmodule
