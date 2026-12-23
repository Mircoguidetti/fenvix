module q(input clk, input rst_n, input [3:0] a, output reg [3:0] o);
  logic rst; assign rst = ~rst_n;
  always @(posedge clk or posedge rst) if (rst) o <= 4'd5; else o <= a;
endmodule
