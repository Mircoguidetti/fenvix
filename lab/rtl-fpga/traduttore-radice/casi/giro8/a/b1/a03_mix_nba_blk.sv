module a03_mix_nba_blk(input clk, input s, input [7:0] d, input [7:0] e, output reg [7:0] q);
always @(posedge clk) begin q <= d; if (s) q = e; end
endmodule
