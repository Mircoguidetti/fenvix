module fewi_21(input clk, input [0:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [127:0] y, output logic [63:0] z);
  logic [1:0][63:0] m [3];
  always_comb begin for (int k = 0; k < 3; k++) m[k] = {(128/8){8'hA5}}; m[(e[2] ? r0 : r1)][1'(s0 ^ 1'd1)][31:0] = '0; m[r0][1'(s1 ^ 1'd1)] = m[2][1'd1][31:0] ^ a; end
  assign z = m[r1][s0][63:32];
  assign y = m[r0];
endmodule
