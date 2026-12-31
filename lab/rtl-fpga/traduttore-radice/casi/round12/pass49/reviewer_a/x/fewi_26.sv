module fewi_26(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [63:0] a, b, output logic [255:0] y, output logic [63:0] z);
  logic [3:0][63:0] m [4];
  always_ff @(posedge clk) begin case (e) 0, 1: m[(e[2] ? r0 : r1)][(e[1] ? 2'd0 : 2'd1)][63:32] <= '0; 5: m[1][2'(s0 + 2'd2)][31:0] <= 64'(e); default: m[1][s0] <= a; endcase end
  always_ff @(posedge clk) begin if (s0 < 3) begin if (e[2]) begin m[(e[2] ? r0 : r1)][2'd0] <= m[(e[2] ? r0 : r1)][s1][31:0] ^ a; end end else begin m[3][2'(s0 + 2'd1)][63:32] <= 64'(e); end end
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (a[i % 8]) m[(e[2] ? r0 : r1)][2'(i)] <= m[(e[2] ? r0 : r1)][2'(s1 ^ 2'd1)][31:0]; m[1][(b[i % 8] ? 2'(i) : s1)][31:0] <= 64'(e); end if (s0 == s1) begin if (e[1]) begin m[(e[2] ? r0 : r1)][s1] <= a ^ b; end else begin m[3][2'(s0 + 2'd0)] <= a ^ b; end if (s0 == s1) begin m[2][(e[1] ? 2'd0 : 2'd2)][31:0] <= a + b; end end end
  always_ff @(posedge clk) begin m[(e[2] ? r0 : r1)][2'd1][31:0] <= 64'(e); end
  always_ff @(negedge clk) z <= m[r1][s1];
  assign y = m[r0];
  initial begin for (int k = 0; k < 4; k++) m[k] = 0; end
endmodule
