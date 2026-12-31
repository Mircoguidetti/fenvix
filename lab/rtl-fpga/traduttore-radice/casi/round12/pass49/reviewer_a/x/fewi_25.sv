module fewi_25(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [3:0];
  always_ff @(posedge clk) begin m[r0][32'((e[0] ? s0 : s1)) * 32 +: 32] <= m[0][32'(2'(s0 ^ 2'd1)) * 32 +: 16] ^ a; m[r0][32'((e[1] ? 2'd3 : 2'd0)) * 32 +: 32] <= m[r1][32'(s1) * 32 +: 32] + 1; end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 32 +: 32];
  assign y = m[r0];
  initial begin for (int k = 0; k < 4; k++) m[k] = 0; end
endmodule
