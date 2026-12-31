module fewi_1(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [0:2];
  always @(posedge clk) begin m[r0][32'(2'd3) * 64 +: 64] = a + b; case (e) 0, 1: m[(e[2] ? r0 : r1)][32'(2'(s0 ^ 2'd1)) * 64 +: 64] = a; 5: m[2][32'(s1) * 64 +: 32] = m[2][32'(s0) * 64 +: 64]; default: ; endcase end
  always_ff @(posedge clk) z <= m[r1][32'(s1) * 64 +: 64];
  assign y = m[r0];
  initial begin for (int k = 0; k < 3; k++) m[k] = 0; end
endmodule
