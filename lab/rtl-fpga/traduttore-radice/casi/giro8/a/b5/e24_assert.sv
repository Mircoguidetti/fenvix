module e24_assert(input clk, input [3:0] d, output reg [3:0] q); always @(posedge clk) begin q <= d; assert (d != 20); end
endmodule
