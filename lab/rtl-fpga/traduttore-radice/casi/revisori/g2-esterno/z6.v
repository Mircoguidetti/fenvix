module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] q; localparam [3:0] Z = {4{1'bz}}; always @(posedge clk) begin if (a) q <= Z; else q <= x; end assign y = q; endmodule
