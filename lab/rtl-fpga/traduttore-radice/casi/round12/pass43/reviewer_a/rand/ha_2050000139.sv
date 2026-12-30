module case_2050000139(input clk, rst, input [3:0] we, f, input [3:0][0:0] be, input [3:0][1:0] wa, input [3:0][7:0] wd, input [1:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [15:0] ko, output [1:0] lo);
 logic [7:0] m [4];
 logic [7:0] s;
 logic [3:0][3:0] k;
 logic [1:0] l;
 logic [1:0] ua [4]; logic [7:0] ud [4]; always_comb for (int i=0;i<4;i++) begin ua[i] = wa[i]; ud[i] = wd[3-i]; end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<4;p++) begin: g0 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin m[wa[p]] <= d; if (we[p] & ~f[p]) begin if (we[(p+1)%4]) begin for (int b=0;b<1;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; end end m[ua[p]] <= s; end end end
 for (genvar p=3;p>=0;p--) begin: g1 always_ff @(posedge clk) begin if (wa[p] != ra) begin m[wa[p]] <= wd[p]; end for (int b=0;b<1;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
