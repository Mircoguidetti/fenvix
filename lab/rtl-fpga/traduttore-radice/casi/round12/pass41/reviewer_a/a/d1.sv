// one always_ff that writes arrays in many ways: Log
module l1(input logic clk, rst, we, input logic [2:0] a, b, input logic [3:0] be, input logic [31:0] d, output logic [31:0] q, r);
  logic [31:0] m [8];
  always_ff @(posedge clk) begin
    for (int i = 0; i < 8; i++) if (rst) m[i] <= i * 32'h01010101; else begin
      if (we && a == i) for (int k = 0; k < 4; k++) if (be[k]) m[i][k*8 +: 8] <= d[k*8 +: 8];
      if (b == i) begin m[i][31] <= ^m[i]; if (d[0]) begin m[i] <= m[(i + 1) % 8]; m[b][3:0] <= d[7:4]; end else m[a] <= 0; end
    end
    if (!rst && d[1]) m[b ^ a] <= d; end
  assign q = m[a]; assign r = m[b];
endmodule
module l2(input logic clk, input logic [5:0] a, b, input logic [1:0] op, input logic [7:0] d, output logic [7:0] q, output logic [7:0] s);
  logic [7:0] m [64];
  function automatic logic [7:0] f(input logic [7:0] x, y); if (x > y) return x - y; if (x == y) return 8'hff; return y; endfunction
  always @(posedge clk) begin s = 0;
    for (int i = 0; i < 64; i++) begin
      if (op == 0) m[i] = 0;
      else if (op == 1) begin if (i == a) begin m[i] = f(m[i], d); continue; end if (i == b) begin m[i] = m[a]; break; end m[i][0] = ~m[i][0]; end
      else if (op == 2 && i > 0) m[i] = m[i - 1];
      s = s ^ m[i]; end
    if (op == 3) begin m[a] = d; m[b][7:4] = m[a][3:0]; m[a][2:1] = m[b][5:4]; end q = m[b]; end
endmodule
module l3(input logic clk, input logic [1:0] x, y, input logic [15:0] d, input logic s, u, output logic [15:0] q);
  logic [3:0][3:0][15:0] g; logic [15:0] h [4][4];
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) begin
    if (s) begin if (i == 0) h[i][j] <= d + j; else if (j == 3) h[i][j] <= h[i-1][0]; else h[i][j] <= h[i-1][j+1]; end
    else if (u) begin if (x == i) h[i][y] <= h[i][j]; if (y == j) h[i][j][7:0] <= h[j][i][15:8]; end
    g[i][j] <= h[j][i]; if (i == j) g[i][j][i*4 +: 4] <= d[j*4 +: 4]; end
  assign q = h[x][y] ^ g[y][x];
endmodule
module l4(input logic clk, rst, input logic [4:0] a, input logic [7:0] d, input logic [2:0] k, output logic [7:0] q);
  logic [7:0] m [32], t [32];
  always_comb begin t = m; for (int i = 0; i < 32; i++) begin if (k[0]) t[i] = t[31 - i]; if (k[1] && i[0]) t[i] = t[i - 1] + 1; unique case (k[2:1]) 0: ; 1: t[a] = d; 2: begin t[i][i % 8] = d[i % 8]; if (a == i) t[i] = {t[i][3:0], t[i][7:4]}; end 3: if (i < a) t[i] = d; endcase end end
  always_ff @(posedge clk) if (rst) m <= '{default: 8'h5a}; else m <= t;
  assign q = t[a] ^ m[~a];
endmodule
module l5(input logic clk, input logic [5:0] a, input logic [2:0] c, input logic [7:0] d, output logic [7:0] q);
  logic [7:0] m [40];
  task automatic wr(input int i, input logic [7:0] v); if (v[7]) begin m[i] <= v; return; end m[i][3:0] <= v[3:0]; endtask
  always_ff @(posedge clk) begin for (int i = 0; i < 40; i++) if (c[0]) wr(i, d); else if (c[1]) begin if (i == a) wr(i, ~d); end else wr((i * 7) % 40, d + i); if (c[2]) wr(5, d); end
  assign q = a < 40 ? m[a] : 0;
endmodule
