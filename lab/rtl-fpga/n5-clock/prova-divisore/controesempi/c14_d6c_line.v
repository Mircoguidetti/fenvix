module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`line 8 "@SELF@" 0
  reg [3:0] b = 4'd0;
`line 6 "@SELF@" 0
  // registro k
  // (stessa colonna)
  reg [3:0] k = 4'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  always @(posedge clk or posedge rst) if (rst) b <= 4'd5; else b <= b + x;
  assign o0 = b; assign o1 = k;
endmodule
