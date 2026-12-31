module fewi_16(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [7:0] a, b, output logic [31:0] y, output logic [7:0] z);
  logic [3:0][7:0] m [0:0];
  always_ff @(posedge clk) begin case (e) 0, 1: m[0][2'(s1 ^ 2'd1)] <= m[0][(e[1] ? 2'd1 : 2'd1)] + 1; 5: m[0][2'(s0 ^ 2'd1)][3:0] <= m[(e[2] ? r0 : r1)][2'(s0 + 2'd0)] ^ a; default: ; endcase m[0][2'(s1 ^ 2'd1)] <= m[0][(e[0] ? s0 : s1)][e]; m[0][2'(s1 + 2'd2)][e] <= m[r1][2'(s0 ^ 2'd1)][7:4] ^ a; end
  always_ff @(posedge clk) begin m[0][2'(s0 ^ 2'd1)] <= b; end
  always_ff @(posedge clk) begin if (e[2]) begin m[r0][2'(s1 ^ 2'd1)][e] <= m[r0][s0][3:0] + 1; end else begin if (a > b) begin m[r0][s0][e] <= m[r0][2'(s1 + 2'd0)][7:4] ^ a; m[r1][(e[0] ? s0 : s1)][e] <= a ^ b; end else begin m[0][(e[1] ? 2'd1 : 2'd0)][7:4] <= a; end end m[0][s1][3:0] <= m[r1][(e[0] ? s0 : s1)][7:4]; end
  always_ff @(posedge clk) z <= m[r1][s1];
  assign y = m[r0];
  initial begin for (int k = 0; k < 1; k++) m[k] = 0; end
endmodule
