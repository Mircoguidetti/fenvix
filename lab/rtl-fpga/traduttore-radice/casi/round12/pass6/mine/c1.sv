module c1(input clk, input [1:0] i2u, input signed [5:0] i6s, input [2:0] i3u, output reg q3);
  reg signed [5:0] m [0:3];
  always @(posedge clk) begin m[i2u] <= i6s; q3 <= ((m[2] << 7) < ((m[2] > i2u) ~^ ((i3u) & (-8)))); end
endmodule
