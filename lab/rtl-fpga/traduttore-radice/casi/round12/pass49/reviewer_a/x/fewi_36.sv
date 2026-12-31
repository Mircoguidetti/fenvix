module fewi_36(input clk, input [0:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [127:0] y, output logic [63:0] z);
  logic [127:0] m [0:2];
  always_comb begin for (int k = 0; k < 3; k++) m[k] = '0; m[2][32'(s1) * 64 +: 32] = m[0][32'(1'(s0 ^ 1'd1)) * 64 +: 64]; if (s0 == s1) begin m[r0][32'(s0) * 64 +: 32] = m[0][32'((e[0] ? s0 : s1)) * 64 +: 64] + 1; m[(e[2] ? r0 : r1)][32'(1'd0) * 64 +: 32] = m[1][32'((e[0] ? s0 : s1)) * 64 +: 64] + 1; end if (a > b) begin m[r1][32'(1'(s1 + 1'd1)) * 64 +: 64] = m[0][32'(s1) * 64 +: 32] + 1; end else begin m[1][32'(s0) * 64 +: 64] = 64'(e); end end
  always_ff @(posedge clk) z <= m[r1][32'(s1) * 64 +: 32];
  assign y = m[r0];
endmodule
