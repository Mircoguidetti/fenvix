module race_act(input clk, input x, input [5:0] d, output reg [5:0] q);
  reg a = 0; always @(posedge clk) a = x;
  wire [1:0] k; assign k[0] = a; assign k[1] = k[0] ^ d[0];
  always @(posedge clk) if (k[1]) q <= d;
endmodule
