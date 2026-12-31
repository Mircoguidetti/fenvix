module fewi_14(input clk, input [2:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [159:0] y, output logic [31:0] z);
  logic [4:0][31:0] m [3];
  always_ff @(posedge clk) begin if (e[0]) begin m[1][3'(s1 ^ 3'd1)][31:16] <= a + b; if (e[0]) begin m[0][3'(s1 ^ 3'd1)] <= m[2][3'(s1 ^ 3'd1)][31:16] + 1; m[2][s0][31:16] <= m[0][3'(s1 + 3'd1)][15:0] + 1; end end else begin if (a[0]) begin m[(e[2] ? r0 : r1)][3'(s1 + 3'd3)][15:0] <= m[0][s0] ^ a; end end if (a[0]) begin case (e) 0, 1: m[1][s0] <= b; 5: m[0][3'(s1 + 3'd3)] <= m[1][(e[1] ? 3'd2 : 3'd2)] + 1; default: m[0][s1][31:16] <= b; endcase if (!e[0]) begin m[0][3'(s0 ^ 3'd1)] <= 32'(e); m[0][s1] <= b; end end else begin m[2][3'(s0 ^ 3'd1)][15:0] <= a; end end
  always_ff @(posedge clk) begin if (e[1]) begin if (e == 3) begin m[1][s1] <= a; end end end
  always_ff @(posedge clk) begin m[2][(e[0] ? s0 : s1)] <= a; end
  always_ff @(posedge clk) z <= m[r1][s1];
  assign y = m[r0];
  initial begin for (int k = 0; k < 3; k++) m[k] = 0; end
endmodule
