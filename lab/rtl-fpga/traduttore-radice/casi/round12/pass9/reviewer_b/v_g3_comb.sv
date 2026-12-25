module t(input clk, input [63:0] a, b, input inv, output lt, output [7:0] y);
  wire [64:0] d = {1'b0, a} - {1'b0, b};
  assign lt = d[64] ^ inv; assign y = (d[64] ^ inv) ? a[7:0] : b[7:0];
endmodule
