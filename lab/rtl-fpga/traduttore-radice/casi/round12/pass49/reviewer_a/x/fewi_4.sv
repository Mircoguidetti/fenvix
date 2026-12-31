module fewi_4(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [3];
  always_ff @(posedge clk) begin m[0][32'(2'(s0 ^ 2'd1)) * 32 +: 32] <= m[1][32'(2'(s1 ^ 2'd1)) * 32 + 16 +: 16] ^ a; end
  always_ff @(posedge clk) begin m[(e[2] ? r0 : r1)][32'(s0) * 32 +: 32] <= m[0][32'(2'(s1 ^ 2'd1)) * 32 +: 32] ^ a; m[0][32'((e[0] ? s0 : s1)) * 32 +: 32] <= ~a; if (s0 < 3) begin for (int i = 0; i < 4; i++) begin if (e[i % 3]) m[1][32'(2'(i)) * 32 +: 32] <= a + b; m[0][32'((b[i % 8] ? 2'(i) : s1)) * 32 +: 32] <= a ^ b; end end end
  always_ff @(posedge clk) begin m[2][32'(2'(s1 ^ 2'd1)) * 32 +: 32] <= m[2][32'(2'(s1 ^ 2'd1)) * 32 +: 16] ^ a; end
  always_ff @(posedge clk) z <= m[r1][32'(s1) * 32 +: 32];
  assign y = m[r0];
  initial begin for (int k = 0; k < 3; k++) m[k] = 0; end
endmodule
