module q(input clk, input rst_n, input [3:0] a, output [3:0] o, output [3:0] p);
  reg [3:0] h = 4'd9, k = 4'd10; wire rst = ~rst_n;
  always @(posedge clk or posedge rst) if (rst) h <= 4'd5; else h <= a;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd5; else k <= a;
  assign o = h; assign p = k;
endmodule
