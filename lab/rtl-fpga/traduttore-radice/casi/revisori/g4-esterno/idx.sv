module q(input clk, input [3:0] d, input [2:0] s, output [7:0] o, output [7:0] o2);
  reg [7:0] a = 8'hA5; reg [7:0] b = 8'h3C;
  always @(posedge clk) if (d[0]) a[s] <= d[1];
  always @(posedge clk) if (d[2]) b[s +: 2] <= d[1:0];
  assign o = a; assign o2 = b;
endmodule
