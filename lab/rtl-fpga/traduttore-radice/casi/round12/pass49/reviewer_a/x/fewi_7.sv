module fewi_7(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [3:0][63:0] m [1:0];
  always_comb begin for (int k = 0; k < 2; k++) m[k] = '1; m[r0][(e[1] ? 2'd1 : 2'd2)][63:32] = a; for (int i = 0; i < 4; i++) begin if (e[i % 3]) m[1][2'(i)] = m[(e[2] ? r0 : r1)][s0] ^ a; m[0][(b[i % 8] ? 2'(i) : s1)] = m[1][(e[0] ? s0 : s1)][31:0] ^ a; end m[(e[2] ? r0 : r1)][2'(s1 + 2'd1)][31:0] = m[0][(e[0] ? s0 : s1)][31:0]; end
  always_ff @(negedge clk) z <= m[r1][s1];
  assign y = m[r0];
endmodule
