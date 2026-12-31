module fewi_11(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [3];
  always @(posedge clk) begin m[r1][32'(s1) * 64 +: 32] = m[1][32'((e[0] ? s0 : s1)) * 64 +: 32] ^ a; end
  assign z = m[r1][32'(s0) * 64 +: 64];
  assign y = m[r0];
  initial begin for (int k = 0; k < 3; k++) m[k] = 0; end
endmodule
