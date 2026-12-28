module t(input clk, input [15:0] a, b, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (a * 16'd3 == b) q <= d; else q <= d + 1; endmodule
