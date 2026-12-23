module q(input clk, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  logic [1:0][1:0] pk; reg [3:0] z = 4'd0;
  always @(posedge clk or posedge rst) if (rst) pk <= 4'd10; else pk <= pk;
  always @(posedge clk) z <= x;
  assign o0 = pk; assign o1 = z;
endmodule
