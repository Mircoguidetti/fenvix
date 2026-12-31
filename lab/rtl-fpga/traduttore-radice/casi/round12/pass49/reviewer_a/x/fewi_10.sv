module fewi_10(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [0:2];
  always_ff @(posedge clk) begin m[r0][32'(s0) * 64 +: 64] <= m[r1][32'(s0) * 64 +: 64] + 1; m[(e[2] ? r0 : r1)][32'(s1) * 64 +: 64] <= a; end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 64 +: 32];
  assign y = m[r0];
  initial begin for (int k = 0; k < 3; k++) m[k] = 0; end
endmodule
