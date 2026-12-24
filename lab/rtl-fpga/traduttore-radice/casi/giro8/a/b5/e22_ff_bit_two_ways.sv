module e22_ff_bit_two_ways(input clk, input rst, input [3:0] d, output reg [3:0] q); always @(posedge clk) begin q <= q + 1; if (d[0]) q <= d; if (rst) q <= 0; end
endmodule
