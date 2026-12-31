module fewi_28(input clk, input [0:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [63:0] y, output logic [31:0] z);
  logic [1:0][31:0] m [0:1];
  always_ff @(posedge clk) begin m[0][1'(s1 ^ 1'd1)] <= a; m[0][s0][15:0] <= a + b; m[0][1'd0][31:16] <= 32'(e); end
  always_ff @(posedge clk) begin if (e == 3) begin if (e[1]) begin m[1][1'(s1 ^ 1'd1)] <= a + b; m[1][1'd0] <= m[(e[2] ? r0 : r1)][1'd1][31:16] ^ a; end else begin m[0][1'(s1 + 1'd0)] <= 32'(e); end m[(e[2] ? r0 : r1)][(e[0] ? s0 : s1)] <= a + b; end end
  assign z = m[r1][s0][31:16];
  assign y = m[r0];
  initial begin for (int k = 0; k < 2; k++) m[k] = 0; end
endmodule
