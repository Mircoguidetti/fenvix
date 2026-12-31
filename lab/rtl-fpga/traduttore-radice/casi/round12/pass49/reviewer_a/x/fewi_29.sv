module fewi_29(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [15:0] a, b, output logic [63:0] y, output logic [15:0] z);
  logic [63:0] m [1];
  always_comb begin for (int k = 0; k < 1; k++) m[k] = '0; if (!e[0]) begin m[0][32'((e[0] ? s0 : s1)) * 16 + 8 +: 16] = ~a; m[0][32'(s0) * 16 +: 8] = m[0][32'((e[1] ? 2'd1 : 2'd3)) * 16 +: 16]; end if (a[0]) begin if (e == 3) begin m[0][32'(2'(s0 ^ 2'd1)) * 16 +: 16] = '0; m[0][32'((e[1] ? 2'd2 : 2'd2)) * 16 + 8 +: 16] = m[0][32'(2'(s1 + 2'd1)) * 16 +: 16] ^ a; end end end
  assign z = m[r1][32'(s0) * 16 +: 16];
  assign y = m[r0];
endmodule
