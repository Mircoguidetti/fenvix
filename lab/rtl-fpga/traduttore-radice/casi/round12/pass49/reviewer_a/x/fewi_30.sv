module fewi_30(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [15:0] a, b, output logic [63:0] y, output logic [15:0] z);
  logic [63:0] m [3:0];
  always @(posedge clk) begin m[3][32'(2'd0) * 16 +: 16] = m[r1][32'(2'd3) * 16 +: 8] ^ a; for (int i = 0; i < 4; i++) begin if (a[i % 8]) m[(e[2] ? r0 : r1)][32'(2'(i)) * 16 + 8 +: 8] = b; m[0][32'(2'(i)) * 16 +: 16] = a; end m[r1][32'(2'(s0 ^ 2'd1)) * 16 +: 16] = m[r1][32'(2'(s0 + 2'd3)) * 16 +: 8] + 1; end
  assign z = m[r1][32'(s0) * 16 +: 8];
  assign y = m[r0];
  initial begin for (int k = 0; k < 4; k++) m[k] = 0; end
endmodule
