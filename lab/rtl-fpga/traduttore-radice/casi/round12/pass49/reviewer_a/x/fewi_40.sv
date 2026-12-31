module fewi_40(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [7:0] a, b, output logic [31:0] y, output logic [7:0] z);
  logic [31:0] m [0:0];
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (e[i % 3]) m[(e[2] ? r0 : r1)][32'(2'(i)) * 8 +: 8] <= m[0][32'((e[1] ? 2'd2 : 2'd1)) * 8 +: 8]; m[(e[2] ? r0 : r1)][32'(2'(i)) * 8 +: 8] <= m[(e[2] ? r0 : r1)][32'(s1) * 8 +: 4] ^ a; end case (e) 0, 1: m[r0][32'(s0) * 8 +: 8] <= 8'(e); 5: m[0][32'(s1) * 8 +: 8] <= ~a; default: m[r1][32'((e[0] ? s0 : s1)) * 8 +: 8] <= m[0][32'((e[1] ? 2'd3 : 2'd2)) * 8 +: 4] + 1; endcase end
  always_ff @(posedge clk) begin if (e[0]) begin m[0][32'(s1) * 8 +: 8] <= a ^ b; if (!e[0]) begin m[0][32'(s0) * 8 +: 8] <= m[0][32'(s1) * 8 +: 4] + 1; end end m[r1][32'(s0) * 8 + 4 +: 4] <= m[r1][32'((e[0] ? s0 : s1)) * 8 +: 8] ^ a; end
  assign z = m[r1][32'(s0) * 8 +: 8];
  assign y = m[r0];
  initial begin for (int k = 0; k < 1; k++) m[k] = 0; end
endmodule
