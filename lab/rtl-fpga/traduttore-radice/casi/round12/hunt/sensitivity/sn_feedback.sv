module sn_feedback(input clk, input [7:0] a, input c, output logic [7:0] y, z);
  wire [7:0] w = y; always_comb begin y = a + 1; z = c ? w : a; end
endmodule
