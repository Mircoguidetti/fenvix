module t(input clk, input [3:0] d, output [3:0] y); reg [3:0] q; reg [3:0] c = 4'd3; initial q = c + 1;
 always @(posedge clk) begin if (d[0]) q <= d; c <= c + 1; end assign y = q ^ c; endmodule
