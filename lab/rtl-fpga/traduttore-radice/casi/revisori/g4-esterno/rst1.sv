module q(input clk, input [3:0] d, output [3:0] o, output [3:0] o2);
  wire rst = 1'b1;
  reg [3:0] a, b;
  always @(posedge clk or posedge rst) if (rst) a <= 4'd5; else a <= d;
  always @(posedge clk) b <= d;
  assign o = a; assign o2 = b;
endmodule
