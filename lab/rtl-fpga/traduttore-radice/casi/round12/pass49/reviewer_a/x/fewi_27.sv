module fewi_27(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [1];
  always @(posedge clk) begin m[r0][32'(2'(s1 ^ 2'd1)) * 32 +: 32] = a; if (e == 3) begin m[r0][32'(2'd3) * 32 +: 32] = '0; end else begin m[(e[2] ? r0 : r1)][32'(2'd1) * 32 +: 16] = m[(e[2] ? r0 : r1)][32'(2'(s0 ^ 2'd1)) * 32 +: 16]; end end
  assign z = m[r1][32'(s0) * 32 +: 32];
  assign y = m[r0];
  initial begin for (int k = 0; k < 1; k++) m[k] = 0; end
endmodule
