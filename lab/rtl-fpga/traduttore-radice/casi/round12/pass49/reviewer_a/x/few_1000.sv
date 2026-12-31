module few_1000(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [15:0] a, b, output logic [63:0] y, output logic [15:0] z);
  logic [63:0] m [0:2];
  always_ff @(posedge clk) begin if (s0 == s1) begin case (e) 0, 1: m[0][32'(2'(s1 + 2'd3)) * 16 +: 8] <= m[0][32'(2'(s1 + 2'd1)) * 16 + 8 +: 16]; 5: m[0][32'(2'(s1 ^ 2'd1)) * 16 +: 16] <= a; default: ; endcase end else begin if (s0 == s1) begin m[0][32'((e[1] ? 2'd1 : 2'd0)) * 16 +: 16] <= ~a; end end case (e) 0, 1: m[0][32'((e[1] ? 2'd2 : 2'd2)) * 16 +: 16] <= '0; 5: m[(e[2] ? r0 : r1)][32'(s0) * 16 + 8 +: 8] <= m[0][32'(s0) * 16 +: 8] + 1; default: ; endcase if (e[0]) begin m[2][32'(2'(s1 ^ 2'd1)) * 16 + 8 +: 8] <= m[1][32'(2'(s0 + 2'd0)) * 16 +: 16] ^ a; end else begin m[0][32'((e[0] ? s0 : s1)) * 16 +: 8] <= a; end end
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (i > s0) m[1][32'(2'(i)) * 16 +: 16] <= a + b; m[1][32'((b[i % 8] ? 2'(i) : s1)) * 16 +: 8] <= b; end end
  always_ff @(posedge clk) begin m[2][32'(s0) * 16 +: 8] <= m[2][32'(s1) * 16 +: 16] + 1; m[0][32'(2'(s1 + 2'd0)) * 16 +: 8] <= m[2][32'(2'(s0 ^ 2'd1)) * 16 +: 16] ^ a; m[0][32'(2'd0) * 16 +: 16] <= m[2][32'((e[0] ? s0 : s1)) * 16 +: 8] ^ a; end
  always_ff @(posedge clk) z <= m[r1][32'(s1) * 16 +: 16];
  assign y = m[r0];
endmodule
