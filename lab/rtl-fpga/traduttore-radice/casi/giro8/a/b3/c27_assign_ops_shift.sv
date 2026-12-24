module c27_assign_ops_shift(input clk, input signed [7:0] a, input [2:0] n, output reg signed [7:0] q, output reg signed [7:0] r); reg signed [7:0] t; always @(posedge clk) begin t = a; t >>>= n; t *= 3; t -= n; t /= 2; q <= t; t = a; t %= 5; t <<= 1; t |= 1; r <= t; end
endmodule
