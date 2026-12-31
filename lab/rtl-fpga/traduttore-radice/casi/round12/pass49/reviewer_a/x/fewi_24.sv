module fewi_24(input clk, input [0:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [127:0] y, output logic [63:0] z);
  logic [1:0][63:0] m [1];
  always @(posedge clk) begin if (!e[0]) begin m[r0][s1][63:32] = m[r1][s0] + 1; end else begin m[0][(e[1] ? 1'd1 : 1'd1)] = b; end if (e == 3) begin if (s0 == s1) begin m[0][(e[1] ? 1'd1 : 1'd0)] = m[(e[2] ? r0 : r1)][1'd0][63:32] ^ a; m[r0][1'(s0 ^ 1'd1)] = m[0][1'd1] ^ a; end m[0][s1] = a; end else begin if (a[0]) begin m[0][(e[0] ? s0 : s1)][63:32] = m[(e[2] ? r0 : r1)][1'(s1 + 1'd1)] ^ a; m[0][1'(s1 ^ 1'd1)] = m[0][(e[1] ? 1'd0 : 1'd1)] + 1; end end end
  assign z = m[r1][s0][31:0];
  assign y = m[r0];
  initial begin for (int k = 0; k < 1; k++) m[k] = 0; end
endmodule
