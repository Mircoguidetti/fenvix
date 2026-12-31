module few_1027(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [0:1];
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (i > s0) break; m[(e[2] ? r0 : r1)][32'(2'(i)) * 32 + 16 +: 16] <= b; end for (int i = 0; i < 4; i++) begin if (e[i % 3]) break; m[(e[2] ? r0 : r1)][32'(2'(i)) * 32 +: 16] <= m[0][32'(s0) * 32 +: 16] ^ a; end end
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (i > s0) m[1][32'(2'(i)) * 32 +: 32] <= m[1][32'(s0) * 32 +: 16] + 1; m[1][32'((b[i % 8] ? 2'(i) : s1)) * 32 +: 32] <= a; end end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 32 + 16 +: 32];
  assign y = m[r0];
endmodule
