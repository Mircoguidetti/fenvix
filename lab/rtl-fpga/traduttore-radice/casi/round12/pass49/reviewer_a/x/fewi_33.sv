module fewi_33(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [255:0] m [1];
  always @(posedge clk) begin if (e[0]) begin if (e[1]) begin m[r0][32'(2'(s1 ^ 2'd1)) * 64 +: 64] = a + b; m[0][32'(2'(s1 ^ 2'd1)) * 64 +: 32] = m[0][32'(2'(s0 + 2'd3)) * 64 +: 32]; end else begin m[r1][32'((e[0] ? s0 : s1)) * 64 +: 32] = m[r1][32'(2'(s0 + 2'd3)) * 64 +: 64] ^ a; end end else begin m[0][32'((e[0] ? s0 : s1)) * 64 +: 64] = m[r1][32'(2'(s0 + 2'd1)) * 64 +: 64] ^ a; end m[0][32'(2'd1) * 64 +: 32] = a ^ b; m[0][32'(s1) * 64 +: 64] = 64'(e); end
  assign z = m[r1][32'(s0) * 64 +: 64];
  assign y = m[r0];
  initial begin for (int k = 0; k < 1; k++) m[k] = 0; end
endmodule
