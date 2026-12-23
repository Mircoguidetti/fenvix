module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] q; always @(posedge clk) begin q <= x; if (a) q[1:0] <= 2'bz1; end assign y = q; endmodule
