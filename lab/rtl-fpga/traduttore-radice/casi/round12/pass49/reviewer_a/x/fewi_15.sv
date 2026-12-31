module fewi_15(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [7:0] a, b, output logic [31:0] y, output logic [7:0] z);
  logic [31:0] m [3:0];
  always_comb begin for (int k = 0; k < 4; k++) m[k] = '1; m[r1][32'(2'(s0 ^ 2'd1)) * 8 +: 4] = m[2][32'(s1) * 8 + 4 +: 4] + 1; if (s0 == s1) begin m[(e[2] ? r0 : r1)][32'(2'(s1 + 2'd3)) * 8 +: 8] = '0; m[2][32'(s0) * 8 +: 4] = b; end m[2][32'(2'(s1 ^ 2'd1)) * 8 +: 8] = 8'(e); end
  assign z = m[r1][32'(s0) * 8 +: 8];
  assign y = m[r0];
endmodule
