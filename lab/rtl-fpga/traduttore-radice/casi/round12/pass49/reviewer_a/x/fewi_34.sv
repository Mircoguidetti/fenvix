module fewi_34(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [0:0];
  always_ff @(posedge clk) begin m[(e[2] ? r0 : r1)][32'(s1) * 32 +: 32] <= b; if (!e[0]) begin m[0][32'((e[1] ? 2'd2 : 2'd2)) * 32 +: 32] <= ~a; m[0][32'(s1) * 32 +: 32] <= m[r1][32'(s1) * 32 +: 16] + 1; end else begin m[0][32'(s0) * 32 +: 32] <= b; end end
  always_ff @(posedge clk) begin case (e) 0, 1: m[r1][32'(2'(s1 ^ 2'd1)) * 32 +: 32] <= m[0][32'(s0) * 32 +: 32]; 5: m[0][32'((e[0] ? s0 : s1)) * 32 +: 32] <= m[(e[2] ? r0 : r1)][32'((e[0] ? s0 : s1)) * 32 + 16 +: 32]; default: ; endcase m[0][32'(2'(s0 + 2'd1)) * 32 +: 32] <= m[r0][32'(s0) * 32 +: 16] ^ a; if (!e[0]) begin m[r0][32'(s1) * 32 + 16 +: 32] <= '0; if (e == 3) begin m[0][32'(s0) * 32 +: 16] <= m[0][32'(2'(s1 ^ 2'd1)) * 32 +: 32] ^ a; m[r1][32'(2'd0) * 32 +: 32] <= a; end end end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 32 +: 32];
  assign y = m[r0];
  initial begin for (int k = 0; k < 1; k++) m[k] = 0; end
endmodule
