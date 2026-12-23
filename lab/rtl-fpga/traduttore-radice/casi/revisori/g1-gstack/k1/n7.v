module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] a, b; wire nclk = ~clk;
  always @(negedge nclk or negedge rst_n) if (!rst_n) a <= 4'd5; else a <= x;
  always @(posedge clk) b <= a;
  assign o0 = a; assign o1 = b;
endmodule
