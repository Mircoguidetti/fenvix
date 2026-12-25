module t(input clk, input [1:0] op, input [15:0] a, b, output logic [3:0][3:0] r, output logic [3:0] z, c);
  // BCD adder
  logic [4:0] d; always_comb begin d = 0; for (int i = 0; i < 4; i++) begin d = 5'(a[4*i+:4]) + 5'(b[4*i+:4]) + 5'(i == 0 ? op[0] : c[i-1]); if (d > 9) d = d + 6; c[i] = d[4]; r[i] = d[3:0]; z[i] = r[i] == 0; end end
endmodule
