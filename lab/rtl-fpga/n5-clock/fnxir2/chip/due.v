module due(input clka, input clkb, input rst, input rst_n, input [7:0] x, output [7:0] ya, output [7:0] yb, output [7:0] yc);
  reg [7:0] a, b, c, d;
  reg [7:0] m [0:3];
  always @(posedge clka) begin a <= a + x; m[x[1:0]] <= a; end
  always @(posedge clkb or posedge rst) if (rst) b <= 8'd7; else b <= b ^ a;
  always @(negedge clkb) c <= m[b[1:0]] + 1;
  always @(posedge clka or negedge rst_n) if (!rst_n) d <= 8'd3; else d <= d + b;
  assign ya = a; assign yb = b; assign yc = c ^ d;
endmodule
