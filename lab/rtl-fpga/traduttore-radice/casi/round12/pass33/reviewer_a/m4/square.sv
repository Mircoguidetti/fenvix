module t(input clk, input [15:0] x, input [31:0] lim, output logic a, b, c); always_ff @(posedge clk) begin a <= x*x < 32'd1000000; b <= x*x == 32'd15129; c <= x*x >= lim; end endmodule
