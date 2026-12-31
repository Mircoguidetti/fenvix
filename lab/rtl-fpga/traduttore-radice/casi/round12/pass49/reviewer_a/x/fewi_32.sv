module fewi_32(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [3:0][63:0] m [0:1];
  always_ff @(posedge clk) begin if (e[2]) begin if (s0 == s1) begin m[(e[2] ? r0 : r1)][(e[1] ? 2'd2 : 2'd3)] <= '0; m[1][2'd0][31:0] <= 64'(e); end m[(e[2] ? r0 : r1)][(e[1] ? 2'd0 : 2'd0)] <= b; end end
  always_ff @(posedge clk) begin if (e[2]) begin m[0][(e[1] ? 2'd2 : 2'd2)] <= m[r1][2'(s0 ^ 2'd1)][31:0] + 1; end else begin if (s0 < 3) begin m[0][s1] <= ~a; end else begin m[1][(e[0] ? s0 : s1)] <= m[0][2'(s1 ^ 2'd1)] + 1; end end m[0][2'(s1 ^ 2'd1)] <= a; end
  always_ff @(posedge clk) begin m[0][(e[0] ? s0 : s1)][31:0] <= m[r1][2'd1]; for (int i = 0; i < 4; i++) begin if (a[i % 8]) m[0][2'(i)] <= m[1][s0][31:0]; m[0][(b[i % 8] ? 2'(i) : s1)][31:0] <= a; end end
  always_ff @(posedge clk) z <= m[r1][s1];
  assign y = m[r0];
  initial begin for (int k = 0; k < 2; k++) m[k] = 0; end
endmodule
