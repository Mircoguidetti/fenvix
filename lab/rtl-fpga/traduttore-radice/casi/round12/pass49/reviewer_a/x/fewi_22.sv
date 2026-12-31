module fewi_22(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [0:3];
  always_ff @(posedge clk) begin m[r1][32'(2'(s0 ^ 2'd1)) * 32 +: 16] <= b; case (e) 0, 1: m[r0][32'((e[1] ? 2'd0 : 2'd3)) * 32 +: 32] <= m[(e[2] ? r0 : r1)][32'((e[0] ? s0 : s1)) * 32 +: 32] ^ a; 5: m[(e[2] ? r0 : r1)][32'((e[1] ? 2'd3 : 2'd0)) * 32 +: 16] <= m[r1][32'(s0) * 32 +: 16] ^ a; default: m[3][32'(2'(s1 + 2'd2)) * 32 +: 32] <= '0; endcase end
  assign z = m[r1][32'(s0) * 32 +: 16];
  assign y = m[r0];
  initial begin for (int k = 0; k < 4; k++) m[k] = 0; end
endmodule
