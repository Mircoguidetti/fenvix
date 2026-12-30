// memories: rom from an initial loop, ram with reset of all the words, three dimensional memory with bank select, read enable and output reg, write mask by bits
module f05 (input logic clk, rst, input logic [9:0] a, input logic [1:0] bk, input logic [15:0] d, bm, input logic w, re, output logic [15:0] q, r, output logic [7:0] ro, output logic [3:0] v3);
  logic [15:0] m [4][256]; logic [7:0] rom [64]; logic [3:0] t [2][3][5]; initial for (int i = 0; i < 64; i++) rom[i] = 8'((i * 37) ^ (i >> 2));
  always_ff @(posedge clk) begin if (w) m[bk][a[7:0]] <= (m[bk][a[7:0]] & ~bm) | (d & bm); if (re) q <= m[bk][a[7:0]]; r <= re ? q : r; ro <= rom[a[5:0] ^ d[5:0]]; end
  always_ff @(posedge clk) if (rst) t <= '{default: '{default: '{default: 4'd5}}}; else if (w && a[2:1] < 3 && a[5:3] < 5) t[a[0]][a[2:1]][a[5:3]] <= d[3:0]; else if (re) t[0] <= t[1];
  assign v3 = t[d[0]][d[2:1]][d[5:3]];
endmodule
