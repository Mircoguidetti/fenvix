//C clk=2
module b_incr(input clk, input [3:0] d, output reg [7:0] q, output reg [7:0] n); integer k; always @(posedge clk) begin k = d; q <= k++ + ++k; n = k--; n += d; n <<= 1; n ^= 8'h55; n -= k; end endmodule
