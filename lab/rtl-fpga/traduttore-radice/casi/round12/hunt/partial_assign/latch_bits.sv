module latch_bits(input clk, input [2:0] i, input en, input [7:0] d, output logic [7:0] q);
  always_latch if (en) q[i] = d[i];
endmodule
