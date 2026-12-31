module fewi_12(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [4];
  always_ff @(posedge clk) begin m[0][32'(s1) * 64 +: 32] <= m[0][32'(2'(s0 ^ 2'd1)) * 64 +: 64]; case (e) 0, 1: m[(e[2] ? r0 : r1)][32'((e[0] ? s0 : s1)) * 64 +: 32] <= m[(e[2] ? r0 : r1)][32'(2'(s1 ^ 2'd1)) * 64 +: 32] ^ a; 5: m[0][32'(s0) * 64 +: 64] <= '0; default: ; endcase m[(e[2] ? r0 : r1)][32'(2'(s1 + 2'd1)) * 64 +: 32] <= m[(e[2] ? r0 : r1)][32'(2'(s1 ^ 2'd1)) * 64 +: 64] ^ a; end
  always_ff @(posedge clk) begin if (s0 < 3) begin m[1][32'(2'(s1 + 2'd1)) * 64 +: 64] <= m[2][32'((e[1] ? 2'd3 : 2'd1)) * 64 +: 64] ^ a; end else begin m[(e[2] ? r0 : r1)][32'(2'd1) * 64 + 32 +: 32] <= a + b; end m[1][32'((e[1] ? 2'd3 : 2'd1)) * 64 +: 32] <= a + b; m[1][32'(s1) * 64 +: 64] <= '0; end
  always_ff @(posedge clk) begin m[2][32'(2'(s0 + 2'd1)) * 64 +: 64] <= a + b; for (int i = 0; i < 4; i++) begin if (i > s0) m[2][32'(2'(i)) * 64 +: 64] <= b; m[2][32'(2'(i)) * 64 +: 64] <= m[2][32'((e[0] ? s0 : s1)) * 64 +: 64] ^ a; end end
  always_ff @(posedge clk) begin m[3][32'(s1) * 64 +: 32] <= '0; m[2][32'(s0) * 64 +: 32] <= m[3][32'(2'(s1 + 2'd3)) * 64 +: 64] ^ a; m[2][32'(s0) * 64 +: 32] <= a + b; end
  assign z = m[r1][32'(s0) * 64 + 32 +: 64];
  assign y = m[r0];
  initial begin for (int k = 0; k < 4; k++) m[k] = 0; end
endmodule
