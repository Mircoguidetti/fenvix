module fewi_37(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [3:0];
  always_comb begin for (int k = 0; k < 4; k++) m[k] = '0; m[0][32'(2'(s0 + 2'd0)) * 64 +: 32] = b; m[(e[2] ? r0 : r1)][32'((e[0] ? s0 : s1)) * 64 +: 64] = '0; end
  always_ff @(posedge clk) z <= m[r1][32'(s1) * 64 +: 32];
  assign y = m[r0];
endmodule
