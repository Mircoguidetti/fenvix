module case_2050000197(input clk, rst, input [1:0] we, f, input [1:0][0:0] be, input [1:0][2:0] wa, input [1:0][7:0] wd, input [2:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [7:0] ko, output [2:0] lo);
 logic [7:0] m [8];
 logic [7:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 logic [2:0] ua [2]; logic [7:0] ud [2]; always_comb for (int i=0;i<2;i++) begin ua[i] = wa[i]; ud[i] = wd[1-i]; end
 for (genvar p=0;p<2;p++) begin: g0 always_ff @(posedge clk) begin m[wa[p]] <= (d + 8'(p)); m[ua[p]] <= s; if (we[p] && p != 1) begin for (int b=0;b<1;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; l <= wa[p]; m[wa[p]] <= wd[p]; end else begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
