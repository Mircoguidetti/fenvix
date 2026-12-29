module t(input clk, input [3:0] d, output reg [3:0] q, w); reg c; always @(posedge clk) begin c = d[0]; w <= d; end always @(posedge c) q <= w; endmodule
