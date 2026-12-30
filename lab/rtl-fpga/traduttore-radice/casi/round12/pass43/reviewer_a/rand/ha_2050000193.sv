module case_2050000193(input clk, rst, input [1:0] we, f, input [1:0][1:0] be, input [1:0][2:0] wa, input [1:0][15:0] wd, input [2:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [7:0] ko, output [2:0] lo);
 logic [15:0] m [8];
 logic [15:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 logic [2:0] ua [2]; logic [15:0] ud [2]; always_comb for (int i=0;i<2;i++) begin ua[i] = wa[i]; ud[i] = wd[1-i]; end
 for (genvar p=0;p<2;p++) begin: g0 always_ff @(posedge clk) begin if (f[p]) begin if (be[p][0]) begin for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; k[p] <= k[p] + 1; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); l <= ua[p]; end m[ua[p]] <= ud[p]; end l <= ua[p]; end end
 for (genvar p=0;p<2;p++) begin: g1 always_ff @(posedge clk) begin if (we[p] & ~f[p]) begin s <= d; for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end else begin l <= ua[p]; if (we[p] & ~f[p]) begin m[ua[p]] <= ~wd[p]; for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
