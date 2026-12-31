module few_1149(input clk, input [1:0] s0, s1, input [1:0] r0, r1, input [2:0] e, input [7:0] a, b, output logic [31:0] y, output logic [7:0] z);
  logic [3:0][7:0] m [0:2];
  always_ff @(posedge clk) begin case (e) 0, 1: m[0][s1][7:4] <= a ^ b; 5: m[r0][2'd1] <= a + b; default: ; endcase m[(e[2] ? r0 : r1)][(e[1] ? 2'd3 : 2'd2)] <= m[0][s1][3:0] ^ a; if (e[0]) begin if (e[2]) begin m[2][2'd1][3:0] <= b; end end else begin m[0][2'(s0 + 2'd2)] <= m[0][s0][3:0]; end end
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (e[i % 3]) break; m[(e[2] ? r0 : r1)][2'(i)][7:4] <= ~a; end end
  always_ff @(negedge clk) z <= m[r1][s1][3:0];
  assign y = m[r0];
endmodule
