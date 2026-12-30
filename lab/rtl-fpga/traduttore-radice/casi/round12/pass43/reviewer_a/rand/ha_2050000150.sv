module case_2050000150(input clk, rst, input [3:0] we, f, input [3:0][1:0] be, input [3:0][1:0] wa, input [3:0][15:0] wd, input [1:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [15:0] ko, output [1:0] lo);
 logic [3:0][15:0] m;
 logic [15:0] s;
 logic [3:0][3:0] k;
 logic [1:0] l;
 logic [1:0] ua [4]; logic [15:0] ud [4]; always_comb for (int i=0;i<4;i++) begin ua[i] = wa[i]; ud[i] = wd[3-i]; end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<4;p++) begin: g0 always_ff @(posedge clk) begin if (we[p] && p != 1) begin l <= ua[p]; for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; end end
 for (genvar p=0;p<4;p++) begin: g1 always_ff @(posedge clk) begin automatic logic [15:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; k[p] <= k[p] + 1; l <= ua[p]; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
