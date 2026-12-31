module fewi_19(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [3:0][63:0] m [1:0];
  always @(posedge clk) begin m[r1][2'(s0 ^ 2'd1)][63:32] = b; case (e) 0, 1: m[(e[2] ? r0 : r1)][s1][31:0] = a + b; 5: m[0][s1][63:32] = m[(e[2] ? r0 : r1)][s1] ^ a; default: ; endcase m[(e[2] ? r0 : r1)][(e[1] ? 2'd3 : 2'd0)] = m[0][2'(s1 + 2'd0)]; end
  assign z = m[r1][s0][63:32];
  assign y = m[r0];
  initial begin for (int k = 0; k < 2; k++) m[k] = 0; end
endmodule
