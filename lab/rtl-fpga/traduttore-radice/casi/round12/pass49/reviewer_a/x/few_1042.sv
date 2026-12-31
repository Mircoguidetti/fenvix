module few_1042(input clk, input [0:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [7:0] a, b, output logic [15:0] y, output logic [7:0] z);
  logic [15:0] m [2];
  always_ff @(posedge clk) begin for (int i = 0; i < 2; i++) begin if (e[i % 3]) break; m[(e[2] ? r0 : r1)][32'((b[i % 8] ? 1'(i) : s1)) * 8 +: 8] <= ~a; end end
  always_ff @(posedge clk) begin if (a[0]) begin m[1][32'(s0) * 8 +: 8] <= m[1][32'((e[1] ? 1'd0 : 1'd0)) * 8 +: 8] + 1; end end
  always_ff @(negedge clk) z <= m[r1][32'(s1) * 8 +: 8];
  assign y = m[r0];
endmodule
