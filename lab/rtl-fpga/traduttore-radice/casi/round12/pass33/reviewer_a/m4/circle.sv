module t(input clk, input [15:0] x, y, input v, output logic in); always_ff @(posedge clk) if (v) in <= x*x + y*y <= 32'd10000; endmodule
