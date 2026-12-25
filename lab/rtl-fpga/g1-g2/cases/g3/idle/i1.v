module i1(input clk, input [3:0] req, output idle, output reg [3:0] q);
  initial q = 0; assign idle = ~|req; always @(posedge clk) q <= req;
endmodule
