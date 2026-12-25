module g(input clk, input [3:0] in, output [3:0] y, output [3:0] q);
  reg [3:0] r = 1; assign q = r; assign y = q ^ in; always @(posedge clk) r <= r + in;
endmodule
