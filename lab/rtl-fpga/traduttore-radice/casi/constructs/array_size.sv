module array_size(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] m [2:9]; always @(posedge clk) begin m[i + 2] <= d; q <= $size(m) + $high(m) * 16 + $low(m) * 256 + $left(d) + $right(d) + $increment(d) + m[i + 2]; end
endmodule

