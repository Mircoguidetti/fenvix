module t(input clk, input s, input [3:0] d, output reg [3:0] q); reg sr, h; always @(posedge clk) begin sr <= s; h <= ~h; end wire c = sr ? clk : h; always @(posedge c) q <= q + d; endmodule
