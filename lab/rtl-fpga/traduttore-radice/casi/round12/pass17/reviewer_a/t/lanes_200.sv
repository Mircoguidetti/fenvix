module t(input clk, input signed [31:0] a, output signed [31:0] o [200]); wire signed [31:0] m = 32'sh80000000, n = -1; for (genvar i = 0; i < 200; i++) begin : g assign o[i] = m / n; end endmodule
