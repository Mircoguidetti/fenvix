//C clk=2
module u_g_pos1(input clk, input [7:0] c, input [1:0] a, input [2:0] s, t, input [11:0] d, e, output logic [11:0] q, y, output logic [3:0] z);
  logic [11:0] m [4]; logic [11:0] n;
  function automatic logic [3:0] f(input logic [7:0] x, input logic [3:0] y); f = y; for (int i = 0; i < 4; i++) if (x[i]) f[i] = ~y[3 - i]; endfunction
  always_latch if (!clk) begin for (int i = 0; i < 4; i++) begin if (t[0]) begin m[2][(i * 1) +: 3] = d[9 +: 3]; case (s[1:0]) 0: m[i][(3 * t[0] + 4) +: 3] = 3'(f(c, d[3 +: 4])); 1, 2: begin m[1][0 +: 1] = 1'(d[4 +: 1] + c); m[3] = d; end default: if (i == a) begin m[i][(4 * t[1:0]) +: 4] = 4'(d[5 +: 4] + c); m[i][(s[0] ? 5 : 0) +: 2] = d[5 +: 2]; end endcase end m[a][s +: 3] = d[1 +: 3]; m[i][(1 * s[0] + 7) +: 1] = e[6 +: 1]; m[i][(4 * t[0] + 3) +: 2] = d[8 +: 2]; if (c[0]) begin if (c[1] & ~c[2]) begin if (c[4]) begin m[0][(1 * t[1:0]) +: 2] = 2'(d[7 +: 2] + c); m[2][(3 * s[0] + 1) +: 1] = d[2 +: 1]; end if (s[2]) begin m[3][t +: 3] = d[3 +: 3]; m[i][(3 * t[0] + 2) +: 2] = 2'(d[9 +: 2] + c); end end m[i][(2 * t[1:0] + 1) +: 2] = ~d[8 +: 2]; end else begin m[0][(s[1] ? 4 : 4) +: 3] = ~d[8 +: 3]; end end end
  assign y = m[a]; always_ff @(posedge clk) q <= m[0] ^ m[3]; assign z = m[2][t +: 4];
endmodule
