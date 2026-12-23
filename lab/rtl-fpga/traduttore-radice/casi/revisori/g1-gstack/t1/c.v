module q(input clk, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] h = 4'd3; reg [1:0] l; reg [3:0] z = 4'd0;
  always @(posedge clk or posedge rst) if (rst) h <= 4'd5; else begin l <= x[1:0]; end
  always @(posedge clk) z <= x;
  assign o0 = h; assign o1 = z;
endmodule
