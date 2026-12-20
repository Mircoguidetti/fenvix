module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1, output [3:0] o2);
  reg [3:0] a;
  reg [3:0] b;   reg [3:0] c = 4'd0;
  wire rst = ~rst_n;
  always @(posedge clk) a <= x;
  always @(posedge clk or posedge rst) if (rst) b <= 4'd5; else b <= a + x;
  always @(posedge clk or negedge rst_n) if (!rst_n) c <= 4'd0; else c <= c;
  assign o0 = a; assign o1 = b; assign o2 = c;
endmodule
