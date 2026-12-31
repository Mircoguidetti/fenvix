module fewi_39(input clk, input [0:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [63:0] y, output logic [31:0] z);
  logic [63:0] m [0:2];
  always_comb begin for (int k = 0; k < 3; k++) m[k] = '0; m[1][32'(1'(s0 ^ 1'd1)) * 32 +: 16] = m[(e[2] ? r0 : r1)][32'(1'd0) * 32 +: 16]; case (e) 0, 1: m[r0][32'(1'(s0 + 1'd1)) * 32 +: 32] = a; 5: m[(e[2] ? r0 : r1)][32'((e[0] ? s0 : s1)) * 32 +: 32] = b; default: ; endcase if (e == 3) begin m[(e[2] ? r0 : r1)][32'(1'(s1 + 1'd1)) * 32 +: 16] = m[2][32'(s1) * 32 +: 32]; end else begin case (e) 0, 1: m[1][32'(1'(s0 + 1'd0)) * 32 +: 32] = a; 5: m[r1][32'((e[0] ? s0 : s1)) * 32 +: 32] = a + b; default: ; endcase end m[2][32'(s0) * 32 +: 16] = m[2][32'(s0) * 32 +: 32]; end
  assign z = m[r1][32'(s0) * 32 +: 32];
  assign y = m[r0];
endmodule
