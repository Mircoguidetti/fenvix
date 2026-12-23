module q(input clk, input [3:0] d, output [3:0] o, output [3:0] o2);
  reg [3:0] r0 = 4'd6, a;
  initial a = r0;
  always @(posedge clk) r0 <= d;
  always @(posedge clk) if (d[0]) a <= a + d;
  assign o = a; assign o2 = r0;
endmodule
