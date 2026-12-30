module case_2050000222(input clk, rst, input [3:0] we, f, input [3:0][1:0] be, input [3:0][2:0] wa, input [3:0][15:0] wd, input [2:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [15:0] ko, output [2:0] lo);
 logic [15:0] m [8];
 logic [15:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 logic [2:0] ua [4]; logic [15:0] ud [4]; always_comb for (int i=0;i<4;i++) begin ua[i] = wa[i]; ud[i] = wd[3-i]; end
 for (genvar p=0;p<4;p++) begin: g0 always_ff @(posedge clk) begin l <= ua[p]; if (we[p] & ~f[p]) begin k[p] <= k[p] + 1; m[ua[p]] <= s; end else begin k[p] <= k[p] + 1; if (we[(p+1)%4]) begin s <= wd[p]; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end if (be[p][0]) begin m[ua[p]] <= wd[p]; s <= ~wd[p]; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); m[ua[p]] <= ~wd[p]; end end for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end
 for (genvar p=3;p>=0;p--) begin: g1 always_ff @(posedge clk) begin m[wa[p]] <= d; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
