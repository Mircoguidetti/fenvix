module fewi_3(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [3:0][31:0] m [2];
  always_comb begin for (int k = 0; k < 2; k++) m[k] = {(128/8){8'hA5}}; m[0][s0] = m[r0][s1] + 1; for (int i = 0; i < 4; i++) begin if (i > s0) m[r1][2'(i)] = m[0][2'(s1 + 2'd1)] ^ a; m[(e[2] ? r0 : r1)][(b[i % 8] ? 2'(i) : s1)] = m[1][s0][15:0] + 1; end end
  assign z = m[r1][s0][31:16];
  assign y = m[r0];
endmodule
