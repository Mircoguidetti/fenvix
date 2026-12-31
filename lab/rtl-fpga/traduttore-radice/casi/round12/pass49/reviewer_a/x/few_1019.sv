module few_1019(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [1:0];
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (i > s0) m[0][32'(2'(i)) * 32 +: 32] <= a ^ b; m[(e[2] ? r0 : r1)][32'(2'(i)) * 32 +: 32] <= m[0][32'(s1) * 32 +: 32] + 1; end end
  always_ff @(posedge clk) begin m[1][32'(s1) * 32 +: 32] <= 32'(e); end
  assign z = m[r1][32'(s0) * 32 +: 16];
  assign y = m[r0];
endmodule
