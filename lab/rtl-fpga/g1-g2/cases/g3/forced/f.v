// the chip itself reads `y`: a bench that forces it changes `q` too
module f(input clk, input [3:0] in, output [3:0] y, output reg [3:0] q, output [3:0] twice);
  initial q = 1;
  assign y = q ^ in; assign twice = q + q;
  always @(posedge clk) q <= y + 1;
endmodule
