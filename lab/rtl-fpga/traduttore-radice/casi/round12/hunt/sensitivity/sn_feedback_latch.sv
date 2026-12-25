module sn_feedback_latch(input clk, input [7:0] a, input c, output logic [7:0] y, z);
  wire [7:0] w = y; always_latch begin if (c) z = w; y = a + 1; end
endmodule
