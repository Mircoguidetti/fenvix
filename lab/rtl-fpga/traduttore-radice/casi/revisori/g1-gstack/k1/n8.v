module q(input clk, input [1:0] rs, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] a, b; wire [1:0] r = ~rs;
  always @(posedge clk or posedge r[0]) if (r[0]) a <= 4'd5; else a <= x;
  always @(posedge clk or negedge rs[1]) if (!rs[1]) b <= 4'd7; else b <= x;
  assign o0 = a; assign o1 = b;
endmodule
