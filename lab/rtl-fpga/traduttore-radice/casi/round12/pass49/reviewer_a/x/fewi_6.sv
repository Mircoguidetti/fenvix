module fewi_6(input clk, input [0:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [127:0] y, output logic [63:0] z);
  logic [127:0] m [0:2];
  always_comb begin for (int k = 0; k < 3; k++) m[k] = {(128/8){8'hA5}}; case (e) 0, 1: m[2][32'(1'(s1 + 1'd1)) * 64 +: 64] = m[1][32'(1'(s1 + 1'd1)) * 64 +: 32] ^ a; 5: m[2][32'(1'd0) * 64 +: 64] = a ^ b; default: m[(e[2] ? r0 : r1)][32'((e[0] ? s0 : s1)) * 64 +: 64] = m[0][32'(1'(s0 ^ 1'd1)) * 64 +: 32]; endcase if (e[0]) begin if (a > b) begin m[r1][32'(1'd1) * 64 +: 64] = '0; end else begin m[(e[2] ? r0 : r1)][32'(1'(s1 + 1'd0)) * 64 +: 64] = m[r1][32'(1'(s0 + 1'd0)) * 64 +: 64]; end end else begin if (e[1]) begin m[1][32'(1'd0) * 64 +: 64] = m[r0][32'(s0) * 64 +: 64] ^ a; end else begin m[r0][32'(1'd0) * 64 +: 64] = a + b; end end m[r0][32'((e[1] ? 1'd1 : 1'd0)) * 64 +: 64] = ~a; m[(e[2] ? r0 : r1)][32'(1'd1) * 64 +: 32] = '0; end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 64 +: 64];
  assign y = m[r0];
endmodule
