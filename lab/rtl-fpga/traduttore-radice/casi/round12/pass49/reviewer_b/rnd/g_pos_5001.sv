//C clk=2
module g_pos_5001(input clk, input [7:0] c, input [2:0] a, input [2:0] s, t, input [7:0] d, e, output logic [7:0] q, y, output logic [3:0] z);
  logic [4:0][7:0] m; logic [7:0] n;
  function automatic logic [3:0] f(input logic [7:0] x, input logic [3:0] y); f = y; for (int i = 0; i < 4; i++) if (x[i]) f[i] = ~y[3 - i]; endfunction
  always_ff @(posedge clk) begin for (int i = 0; i < 5; i++) begin if (s[2]) begin if (c[1] & ~c[2]) begin m[4][(1 * s[1:0] + 1) +: 4] <= 4'(f(c, m[0][1 +: 4])); m[3] <= d; end m[3][(1 * t[0] + 4) +: 1] <= 1'(f(c, m[2][3 +: 4])); end else begin m[i][1 +: 2] <= m[(a < 5 ? a : 0)][1 +: 2]; end m[(a < 5 ? a : 0)][(4 * s[1:0]) +: 2] <= e[6 +: 2]; m[(a < 5 ? a : 0)][3 +: 4] <= 4'(m[(a < 5 ? a : 0)][(3 * s[0] + 1) +: 4] + c); if (t[0]) break; end end
  assign y = m[1]; always_ff @(posedge clk) q <= m[0] ^ m[4]; assign z = m[4][(s % 3 * 2) +: 4];
endmodule
