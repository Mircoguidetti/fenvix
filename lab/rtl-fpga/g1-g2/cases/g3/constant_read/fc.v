module fc(input clk, input [3:0] in, output [3:0] mask, output [3:0] y);
  reg [3:0] q = 0; assign mask = 4'h7; assign y = in & mask ^ q; always @(posedge clk) q <= q + 1;
endmodule
