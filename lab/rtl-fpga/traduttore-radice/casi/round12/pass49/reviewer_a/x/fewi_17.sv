module fewi_17(input clk, input [0:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [127:0] y, output logic [63:0] z);
  logic [127:0] m [1:0];
  always_ff @(posedge clk) begin case (e) 0, 1: m[1][32'((e[0] ? s0 : s1)) * 64 +: 64] <= m[r1][32'((e[1] ? 1'd0 : 1'd1)) * 64 +: 64]; 5: m[(e[2] ? r0 : r1)][32'(s1) * 64 +: 64] <= m[0][32'((e[0] ? s0 : s1)) * 64 + 32 +: 32] + 1; default: m[(e[2] ? r0 : r1)][32'((e[1] ? 1'd0 : 1'd0)) * 64 +: 64] <= a ^ b; endcase m[r1][32'(1'(s0 ^ 1'd1)) * 64 + 32 +: 64] <= a + b; case (e) 0, 1: m[0][32'((e[0] ? s0 : s1)) * 64 +: 32] <= b; 5: m[0][32'(1'(s1 + 1'd1)) * 64 + 32 +: 32] <= m[1][32'((e[1] ? 1'd1 : 1'd0)) * 64 +: 32]; default: ; endcase end
  always_ff @(posedge clk) begin m[0][32'(s1) * 64 +: 32] <= m[0][32'(s0) * 64 +: 32] + 1; if (a > b) begin m[1][32'(s0) * 64 +: 32] <= a; end else begin m[(e[2] ? r0 : r1)][32'(1'(s0 + 1'd0)) * 64 +: 64] <= a; end if (s0 < 1) begin for (int i = 0; i < 2; i++) begin if (a[i % 8]) m[r0][32'(1'(i)) * 64 +: 64] <= ~a; m[0][32'(1'(i)) * 64 +: 32] <= a ^ b; end end else begin for (int i = 0; i < 2; i++) begin if (e[i % 3]) m[0][32'(1'(i)) * 64 + 32 +: 64] <= a ^ b; m[(e[2] ? r0 : r1)][32'(1'(i)) * 64 +: 64] <= m[r0][32'(1'd0) * 64 +: 32] + 1; end end end
  always_ff @(posedge clk) z <= m[r1][32'(s1) * 64 +: 64];
  assign y = m[r0];
  initial begin for (int k = 0; k < 2; k++) m[k] = 0; end
endmodule
