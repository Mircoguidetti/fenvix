module case_2050000223(input clk, rst, input [2:0] we, f, input [2:0][0:0] be, input [2:0][2:0] wa, input [2:0][7:0] wd, input [2:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [11:0] ko, output [2:0] lo);
 logic [7:0] m [8];
 logic [7:0] s;
 logic [2:0][3:0] k;
 logic [2:0] l;
 for (genvar p=2;p>=0;p--) begin: g0 always_ff @(posedge clk) begin automatic logic [7:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<3;p++) begin: g1 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin if (wa[p] != ra) begin if (we[(p+1)%3]) begin l <= wa[p]; end k[p] <= k[p] + 1; m[wa[p]] <= (d + 8'(p)); end if (rst) begin if (we[(p+1)%3]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); l <= wa[p]; end for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end if (we[p] & ~f[p]) begin if (we[p] && p != 1) begin k[p] <= k[p] + 1; k[p] <= k[p] + 1; end if (be[p][0]) begin m[wa[p]] <= s; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end m[wa[p]] <= d; end else begin l <= wa[p]; end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
