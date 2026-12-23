module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n; reg [3:0] a; reg [3:0] b = 4'd2;
  always @(posedge clk or posedge rst) if (rst) a <= 4'd5; else a <= x;
  always @(posedge clk or negedge rst_n) if (!rst_n) b <= 4'd7; else b <= x;
  assign o0 = a; assign o1 = b;
endmodule
