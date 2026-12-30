module case_2050000202(input clk, rst, input [2:0] we, f, input [2:0][1:0] be, input [2:0][1:0] wa, input [2:0][15:0] wd, input [1:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [11:0] ko, output [1:0] lo);
 logic [3:0][15:0] m;
 logic [15:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 for (genvar p=2;p>=0;p--) begin: g0 if (p == 1) begin always_ff @(posedge clk) begin automatic logic [15:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; if (we[p]) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; s <= s; if (we[p] & ~f[p]) begin k[p] <= k[p] + 1; for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end end end else begin always_ff @(posedge clk) begin l <= wa[p]; end end end
 for (genvar p=0;p<3;p++) begin: g1 wire [15:0] h = wd[p] ^ d; always_ff @(posedge clk) begin if (we[(p+1)%3]) begin if (be[p][0]) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end s <= h; for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
