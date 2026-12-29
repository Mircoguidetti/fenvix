module gfmul(input [7:0] a, b, output [7:0] p); function automatic [7:0] f(input [7:0] x, y); logic [7:0] r = 0; for (int i = 0; i < 8; i++) begin if (y[0]) r ^= x; x = {x[6:0], 1'b0} ^ (x[7] ? 8'h1b : 8'h0); y >>= 1; end return r; endfunction assign p = f(a, b); endmodule
module t(input clk, input ld, input [127:0] k, input [3:0][3:0][7:0] s, output logic [3:0][3:0][7:0] q, output logic [0:3][31:0] rk);
  wire [3:0][3:0][7:0] sr, mc; genvar r, c; for (c = 0; c < 4; c++) for (r = 0; r < 4; r++) begin assign sr[c][r] = q[(c + 3 - r) % 4][r]; wire [7:0] t2, t3; gfmul a(sr[c][r], 8'h2, t2), b(sr[c][(r + 1) % 4], 8'h3, t3); assign mc[c][r] = t2 ^ t3 ^ sr[c][(r + 2) % 4] ^ sr[c][(r + 3) % 4]; end
  always_ff @(posedge clk) if (ld) begin q <= s; rk <= k; end else begin q <= mc ^ rk; for (int i = 0; i < 4; i++) rk[i] <= rk[(i + 1) % 4] ^ {rk[i][23:0], rk[i][31:24]} + i; end
endmodule
