module case_2050000109(input clk, rst, input [2:0] we, f, input [2:0][3:0] be, input [2:0][1:0] wa, input [2:0][31:0] wd, input [1:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [11:0] ko, output [1:0] lo);
 logic [31:0] m [4];
 logic [31:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 for (genvar p=2;p>=0;p--) begin: g0 if (p == 1) begin always_ff @(posedge clk) begin automatic logic [31:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; s <= s; if (we[p]) begin if (wa[p] != ra) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; s <= wd[p]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end m[wa[p]] <= ~wd[p]; if (we[p] & ~f[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end end else begin always_ff @(posedge clk) begin l <= wa[p]; if (f[p]) begin k[p] <= k[p] + 1; end for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
