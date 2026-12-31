module fewi_38(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [3:0][63:0] m [3:0];
  always_comb begin for (int k = 0; k < 4; k++) m[k] = {(256/8){8'hA5}}; m[0][(e[1] ? 2'd1 : 2'd0)][31:0] = a ^ b; m[2][(e[1] ? 2'd1 : 2'd1)][31:0] = ~a; case (e) 0, 1: m[2][2'(s1 ^ 2'd1)][63:32] = m[r1][2'(s1 ^ 2'd1)] ^ a; 5: m[1][(e[0] ? s0 : s1)] = 64'(e); default: m[3][(e[1] ? 2'd0 : 2'd1)] = ~a; endcase end
  assign z = m[r1][s0][63:32];
  assign y = m[r0];
endmodule
