module fewi_13(input clk, input [0:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [127:0] y, output logic [63:0] z);
  logic [127:0] m [0:0];
  always_comb begin for (int k = 0; k < 1; k++) m[k] = {(128/8){8'hA5}}; if (e[0]) begin if (!e[0]) begin m[0][32'(1'd1) * 64 + 32 +: 64] = m[0][32'((e[0] ? s0 : s1)) * 64 +: 32] ^ a; end else begin m[0][32'(1'(s1 ^ 1'd1)) * 64 +: 64] = m[0][32'(s0) * 64 +: 64] ^ a; end end for (int i = 0; i < 2; i++) begin if (e[i % 3]) m[r0][32'(1'(i)) * 64 +: 64] = m[0][32'(1'(s0 ^ 1'd1)) * 64 +: 64] + 1; m[0][32'(1'(i)) * 64 +: 64] = 64'(e); end m[0][32'(s0) * 64 + 32 +: 64] = m[0][32'((e[0] ? s0 : s1)) * 64 +: 64] ^ a; end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 64 +: 64];
  assign y = m[r0];
endmodule
