// packed struct table written by fields with case/if, blocking next state, wide vectors >= 4096 bits, nested ifs, reads in one path
module w1(input clk, rst, en, input [6:0] wa, ra, input [1:0] op, input [31:0] d, output logic [31:0] q, output logic [7:0] z);
 typedef struct packed {logic v; logic [6:0] tag; logic [31:0] dat;} e_t; e_t [127:0] t, n;
 always_comb begin n = t; z = 0;
  for (int i = 0; i < 128; i++) begin
   if (op == 1) begin n[i].dat = t[i].dat + 1; if (i == wa) begin n[i].v = 1; n[i].tag = d[6:0]; end else if (d[i%32]) n[i].tag = ~t[i].tag; end
   else if (op == 2) begin if (i > 0) n[i].dat = n[i-1].dat ^ d; n[i].v = 0; end
   else case (d[1:0]) 0: n[i] = '0; 1: n[127-i].tag = 7'(i); 2: begin n[i].v = t[127-i].v; if (en) n[i].dat = {d[15:0], d[31:16]}; end default: ; endcase
  end
  if (en) z = n[ra].tag; end
 always_ff @(posedge clk) if (rst) t <= '0; else t <= n; assign q = t[ra].dat; endmodule
module w2(input clk, rst, input [511:0] a, input [7:0] s, input [2:0] m, output logic [31:0] y, output logic p);
 logic [7:0][15:0][63:0] r; // 8192
 always_ff @(posedge clk) begin
  if (rst) r <= '0; else begin
   for (int i = 0; i < 8; i++) if (m[0] || i == m) for (int j = 0; j < 16; j++) begin
     if (s[7]) begin r[i][j][31:0] <= a[32*j +: 32]; if (s[6]) r[i][j][63:32] <= ~a[32*j +: 32]; end
     else if (s[5]) r[i][j] <= {r[i][j][62:0], r[i][j][63]}; end
   if (s[4]) r[s[2:0]][s[3:0]] <= 64'h1; if (m == 7) r[7] <= '1; for (int k = 0; k < 4; k++) if (a[k]) r[7][k][7:0] <= 8'(k); end end
 assign y = r[m][s[3:0]][31:0]; assign p = ^r; endmodule
module w3(input clk, input [4095:0] a, input [11:0] e, input [1:0] c, output logic [31:0] y, output logic [7:0] w);
 function automatic logic [4095:0] f(input logic [4095:0] a, input [1:0] c, input [11:0] e); f = a; for (int i = 0; i < 64; i++) begin if (c == 0) begin if (i == 32) return f; f[i*64 +: 32] = ~a[i*64 +: 32]; end else if (c == 1) begin f[i*64+32 +: 32] = f[i*64 +: 32]; if (e == i) break; end else f[(63-i)*64 +: 64] = a[i*64 +: 64]; end endfunction
 logic [4095:0] b; always_ff @(posedge clk) b <= f(a, c, e); assign y = b[e[6:0]*32 +: 32]; always_comb begin w = 0; for (int i = 0; i < 4096; i += 64) w ^= b[i +: 8]; end endmodule
module w4(input clk, rst, input [63:0] v, input [7:0] d, input [5:0] ra, input [3:0] m, output logic [63:0] y);
 logic [63:0][63:0] g, h; always_comb begin h = g; for (int r = 0; r < 64; r++) begin if (v[r]) begin h[r] = {g[r][55:0], d}; if (m[0]) h[r][7:4] = 4'(r); if (m[1] && r > 5) h[r-5][63] = 1; end else if (m[2]) begin h[r][0] = 0; h[r][63] = h[r][1]; end if (m[3]) continue; h[r][8] = ^d; end end
 always_ff @(posedge clk) g <= rst ? '0 : h; assign y = g[ra]; endmodule
