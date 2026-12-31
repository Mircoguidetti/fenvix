module few_1122(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [0:0];
  always_ff @(posedge clk) begin if (e == 3) begin for (int i = 0; i < 4; i++) begin if (a[i % 8]) m[r1][32'(2'(i)) * 32 +: 32] <= a; m[r0][32'(2'(i)) * 32 +: 32] <= m[0][32'((e[0] ? s0 : s1)) * 32 +: 32]; end end else begin m[(e[2] ? r0 : r1)][32'(s1) * 32 +: 16] <= '0; end m[r1][32'((e[0] ? s0 : s1)) * 32 +: 32] <= ~a; if (e == 3) begin for (int i = 0; i < 4; i++) begin if (a[i % 8]) m[(e[2] ? r0 : r1)][32'(2'(i)) * 32 +: 32] <= a + b; m[r0][32'(2'(i)) * 32 +: 32] <= b; end end end
  always_ff @(posedge clk) begin if (e[2]) begin for (int i = 0; i < 4; i++) begin if (i > s0) break; m[0][32'((b[i % 8] ? 2'(i) : s1)) * 32 +: 16] <= a ^ b; end end if (a[0]) begin m[0][32'(s0) * 32 +: 32] <= m[0][32'(2'd1) * 32 +: 32] ^ a; end else begin m[0][32'(2'(s1 ^ 2'd1)) * 32 +: 32] <= m[0][32'(s1) * 32 +: 32] + 1; end end
  always_ff @(posedge clk) begin m[r0][32'((e[0] ? s0 : s1)) * 32 +: 32] <= m[r0][32'(s0) * 32 +: 32] ^ a; m[(e[2] ? r0 : r1)][32'((e[1] ? 2'd0 : 2'd3)) * 32 +: 32] <= m[0][32'(s0) * 32 +: 16]; m[0][32'((e[1] ? 2'd3 : 2'd1)) * 32 +: 32] <= m[(e[2] ? r0 : r1)][32'(s1) * 32 +: 32] + 1; end
  assign z = m[r1][32'(s0) * 32 +: 16];
  assign y = m[r0];
endmodule
