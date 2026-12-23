module q(input clk, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] h = 4'd6; reg [1:0] l; reg [3:0] z = 4'd0;
  always @(posedge clk or posedge rst) if (rst) h[1:0] <= 2'd1; else begin l <= x[1:0]; if (x[3] & x[0] & z[1]) h[1:0] <= x[1:0]; end
  always @(posedge clk) if (x[2] & x[1] & z[2]) h[3:2] <= x[3:2];
  always @(posedge clk) z <= x;
  assign o0 = h; assign o1 = z;
endmodule
