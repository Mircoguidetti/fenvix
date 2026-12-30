module case_2050000186(input clk, rst, input [3:0] we, f, input [3:0][3:0] be, input [3:0][1:0] wa, input [3:0][31:0] wd, input [1:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [15:0] ko, output [1:0] lo);
 logic [31:0] m [4];
 logic [31:0] s;
 logic [3:0][3:0] k;
 logic [1:0] l;
 for (genvar p=0;p<4;p++) begin: g0 wire [31:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk) begin automatic logic [31:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; if (wa[p] != ra) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end else begin m[wa[p]] <= h; if (we[p] && p != 1) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end end end else begin always_ff @(posedge clk) begin l <= wa[p]; if (we[p] && p != 1) begin m[wa[p]] <= ~wd[p]; end end end end
 for (genvar p=0;p<4;p++) begin: g1 always_ff @(posedge clk) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; m[wa[p]] <= ~wd[p]; l <= wa[p]; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
