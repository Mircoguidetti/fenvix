module t(input clk, input [15:0] a, b, c, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (a * b + c == 32'd123456) q <= d; else q <= d + 1; endmodule
