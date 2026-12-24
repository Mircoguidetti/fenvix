module latch_big(input en, input [6:0] a, input [6:0] b, input [31:0] d, output [31:0] y);
  reg [31:0] m [128]; always_latch if (en) m[a] = d; assign y = m[b];
endmodule
