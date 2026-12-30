module case_2050000009(input clk, rst, input [2:0] we, f, input [2:0][1:0] be, input [2:0][2:0] wa, input [2:0][15:0] wd, input [2:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [11:0] ko, output [2:0] lo);
 logic [15:0] m [8];
 logic [15:0] s;
 logic [2:0][3:0] k;
 logic [2:0] l;
 logic [2:0] ua [3]; logic [15:0] ud [3]; always_comb for (int i=0;i<3;i++) begin ua[i] = wa[i]; ud[i] = wd[2-i]; end
 for (genvar p=0;p<3;p++) begin: g0 if (p == 1) begin always_ff @(posedge clk) begin if (wa[p] != ra) begin m[wa[p]] <= wd[p]; m[ua[p]] <= ~wd[p]; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; if (we[(p+1)%3]) begin m[ua[p]] <= wd[p]; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; m[wa[p]] <= ~wd[p]; end end s <= d; for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end else begin always_ff @(posedge clk) begin s <= ~wd[p]; end end end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
