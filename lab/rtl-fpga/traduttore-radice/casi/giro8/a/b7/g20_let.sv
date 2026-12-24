module g20_let(input clk, input signed [3:0] a, input [3:0] b, output reg [7:0] q); let mx(x, y) = (x > y) ? x : y; always @(posedge clk) q <= mx(a, b) + mx(b, 4'd3); endmodule
