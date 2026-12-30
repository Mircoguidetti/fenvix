module case_2050000228(input clk, rst, input [1:0] we, f, input [1:0][3:0] be, input [1:0][2:0] wa, input [1:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [7:0] ko, output [2:0] lo);
 logic [31:0] m [8];
 logic [31:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 logic [2:0] ua [2]; logic [31:0] ud [2]; always_comb for (int i=0;i<2;i++) begin ua[i] = wa[i]; ud[i] = wd[1-i]; end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<2;p++) begin: g0 always_ff @(posedge clk) begin m[ua[p]] <= wd[p]; for (int b=0;b<4;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
