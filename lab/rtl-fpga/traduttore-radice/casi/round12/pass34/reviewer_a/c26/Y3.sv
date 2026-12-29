module t(input clk, input e, input [2:0] b, output [3:0] w, output q);
  reg [3:0] m; always_latch if (e) m[2:0] = b; assign w = m; assign q = m == 4'd5;
endmodule
