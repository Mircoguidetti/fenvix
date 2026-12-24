module l16_noreset_in_reset_block(input clk, input rst, input [3:0] d, output reg [3:0] q, r); always @(posedge clk or posedge rst) if (rst) q <= 5; else begin q <= d; r <= q; end endmodule
