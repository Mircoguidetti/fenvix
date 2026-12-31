module fewi_8(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [0:3];
  always_comb begin for (int k = 0; k < 4; k++) m[k] = '1; m[(e[2] ? r0 : r1)][32'(2'(s1 + 2'd3)) * 64 +: 32] = m[r0][32'(2'd0) * 64 +: 64] + 1; if (s0 < 3) begin m[(e[2] ? r0 : r1)][32'(2'd1) * 64 +: 32] = '0; m[(e[2] ? r0 : r1)][32'((e[1] ? 2'd3 : 2'd1)) * 64 +: 64] = m[0][32'(2'(s0 + 2'd0)) * 64 +: 64] + 1; end if (e[1]) begin m[(e[2] ? r0 : r1)][32'(2'd0) * 64 +: 64] = b; end end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 64 +: 32];
  assign y = m[r0];
endmodule
