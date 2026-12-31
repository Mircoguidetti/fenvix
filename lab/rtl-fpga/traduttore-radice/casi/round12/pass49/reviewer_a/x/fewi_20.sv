module fewi_20(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [1:0];
  always @(posedge clk) begin m[0][32'((e[0] ? s0 : s1)) * 32 +: 32] = ~a; m[1][32'(s0) * 32 + 16 +: 32] = m[0][32'((e[0] ? s0 : s1)) * 32 +: 32] ^ a; if (a[0]) begin if (s0 == s1) begin m[0][32'(2'(s1 + 2'd1)) * 32 +: 32] = m[1][32'(2'd2) * 32 +: 16] + 1; m[r1][32'(2'(s0 ^ 2'd1)) * 32 +: 32] = a; end else begin m[0][32'(2'(s1 + 2'd1)) * 32 +: 16] = '0; end end end
  always_ff @(posedge clk) z <= m[r1][32'(s1) * 32 +: 16];
  assign y = m[r0];
  initial begin for (int k = 0; k < 2; k++) m[k] = 0; end
endmodule
