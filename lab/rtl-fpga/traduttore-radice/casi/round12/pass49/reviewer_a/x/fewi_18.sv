module fewi_18(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [0:0];
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (i > s0) m[0][32'(2'(i)) * 64 +: 64] <= m[0][32'((e[0] ? s0 : s1)) * 64 +: 64] + 1; m[0][32'(2'(i)) * 64 +: 32] <= a + b; end if (s0 == s1) begin if (e[1]) begin m[0][32'(2'(s1 + 2'd3)) * 64 +: 32] <= m[0][32'(s1) * 64 +: 64]; m[0][32'(s1) * 64 +: 32] <= 64'(e); end else begin m[0][32'(2'(s0 ^ 2'd1)) * 64 +: 32] <= m[(e[2] ? r0 : r1)][32'(s0) * 64 +: 32]; end m[0][32'(2'(s1 + 2'd0)) * 64 +: 64] <= a + b; end else begin if (a > b) begin m[0][32'(2'd0) * 64 +: 64] <= m[0][32'(s1) * 64 +: 64] ^ a; m[0][32'(s1) * 64 +: 32] <= ~a; end end m[0][32'((e[0] ? s0 : s1)) * 64 +: 64] <= b; end
  assign z = m[r1][32'(s0) * 64 +: 64];
  assign y = m[r0];
  initial begin for (int k = 0; k < 1; k++) m[k] = 0; end
endmodule
