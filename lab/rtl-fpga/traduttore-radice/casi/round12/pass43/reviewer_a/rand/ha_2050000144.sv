module case_2050000144(input clk, rst, input [3:0] we, f, input [3:0][1:0] be, input [3:0][1:0] wa, input [3:0][15:0] wd, input [1:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [15:0] ko, output [1:0] lo);
 logic [15:0] m [4];
 logic [15:0] s;
 logic [3:0][3:0] k;
 logic [1:0] l;
 logic [1:0] ua [4]; logic [15:0] ud [4]; always_comb for (int i=0;i<4;i++) begin ua[i] = wa[i]; ud[i] = wd[3-i]; end
 for (genvar p=0;p<4;p++) begin: g0 wire [15:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk) begin automatic logic [15:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; k[p] <= k[p] + 1; if (be[p][0]) begin m[ua[p]] <= d; k[p] <= k[p] + 1; if (we[p] && p != 1) begin for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; end else begin s <= s; for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; end end for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end else begin always_ff @(posedge clk) begin if (f[p]) begin for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end end end
 for (genvar p=0;p<4;p++) begin: g1 always_ff @(posedge clk) begin s <= ~wd[p]; m[ua[p]] <= d; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
