module fewi_5(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [0:2];
  always @(posedge clk) begin if (s0 < 3) begin m[(e[2] ? r0 : r1)][32'(s0) * 32 +: 16] = b; for (int i = 0; i < 4; i++) begin if (e[i % 3]) m[r0][32'(2'(i)) * 32 +: 32] = '0; m[1][32'((b[i % 8] ? 2'(i) : s1)) * 32 +: 16] = 32'(e); end end case (e) 0, 1: m[2][32'(s0) * 32 +: 32] = m[(e[2] ? r0 : r1)][32'(s0) * 32 +: 16] ^ a; 5: m[1][32'(2'(s1 + 2'd2)) * 32 +: 32] = a ^ b; default: ; endcase end
  always_ff @(posedge clk) z <= m[r1][32'(s1) * 32 + 16 +: 32];
  assign y = m[r0];
  initial begin for (int k = 0; k < 3; k++) m[k] = 0; end
endmodule
