module fewi_9(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [3:0][31:0] m [1];
  always_comb begin for (int k = 0; k < 1; k++) m[k] = {(128/8){8'hA5}}; if (a[0]) begin if (s0 < 3) begin m[r0][(e[0] ? s0 : s1)][15:0] = a; end else begin m[0][2'(s1 ^ 2'd1)][15:0] = ~a; end case (e) 0, 1: m[(e[2] ? r0 : r1)][(e[1] ? 2'd0 : 2'd3)][31:16] = m[0][2'd1] ^ a; 5: m[0][(e[1] ? 2'd0 : 2'd2)] = m[0][2'(s0 + 2'd3)]; default: m[0][(e[1] ? 2'd0 : 2'd2)][31:16] = m[0][s1]; endcase end else begin m[r1][s0] = m[0][(e[1] ? 2'd3 : 2'd0)][15:0]; end m[0][s0][31:16] = '0; m[r1][s1] = m[0][(e[0] ? s0 : s1)] + 1; m[r1][2'd3] = '0; end
  always_ff @(posedge clk) z <= m[r1][s1];
  assign y = m[r0];
endmodule
