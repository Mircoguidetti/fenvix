module q(input clk, input we, input [3:0] x, output [3:0] o0, output [3:0] o1);
  logic [1:0][1:0] pk; reg [3:0] z = 4'd0;
  always @(posedge clk) if (we) pk <= 4'd6;
  always @(posedge clk) z <= x;
  assign o0 = pk; assign o1 = z;
endmodule
