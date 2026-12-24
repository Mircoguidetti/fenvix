module latch_memory(input en, input [1:0] a, input [1:0] b, input [7:0] d, output [7:0] y);
  reg [7:0] m [4]; always_latch if (en) m[a] = d; assign y = m[b];
endmodule
