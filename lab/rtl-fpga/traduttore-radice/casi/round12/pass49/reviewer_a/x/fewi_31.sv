module fewi_31(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [0:1];
  always @(posedge clk) begin m[1][32'((e[1] ? 2'd1 : 2'd0)) * 64 +: 64] = a ^ b; m[0][32'((e[1] ? 2'd3 : 2'd1)) * 64 +: 32] = m[0][32'(2'(s1 ^ 2'd1)) * 64 +: 64] ^ a; end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 64 +: 64];
  assign y = m[r0];
  initial begin for (int k = 0; k < 2; k++) m[k] = 0; end
endmodule
