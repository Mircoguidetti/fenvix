module t(input clk, input [31:0] a, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (a % 1000 == 32'd999) q <= d; else q <= d + 1; endmodule
