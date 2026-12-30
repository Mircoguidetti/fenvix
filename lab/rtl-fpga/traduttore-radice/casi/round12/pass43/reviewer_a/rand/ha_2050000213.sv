module case_2050000213(input clk, rst, input [1:0] we, f, input [1:0][3:0] be, input [1:0][1:0] wa, input [1:0][31:0] wd, input [1:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [7:0] ko, output [1:0] lo);
 logic [31:0] m [4];
 logic [31:0] s;
 logic [1:0][3:0] k;
 logic [1:0] l;
 for (genvar p=0;p<2;p++) begin: g0 if (p == 1) begin always_ff @(posedge clk) begin automatic logic [31:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; if (we[p]) begin k[p] <= k[p] + 1; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end else begin l <= wa[p]; end if (we[p] & ~f[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; if (wa[p] != ra) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end end else begin always_ff @(posedge clk) begin if (we[(p+1)%2]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); s <= wd[p]; end end end end
 for (genvar p=1;p>=0;p--) begin: g1 wire [31:0] h = wd[p] ^ d; always_ff @(posedge clk) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; m[wa[p]] <= s; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
