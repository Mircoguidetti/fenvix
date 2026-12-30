module case_2050000178(input clk, rst, input [3:0] we, f, input [3:0][3:0] be, input [3:0][2:0] wa, input [3:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [15:0] ko, output [2:0] lo);
 logic [31:0] m [8];
 logic [31:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 logic [2:0] ua [4]; logic [31:0] ud [4]; always_comb for (int i=0;i<4;i++) begin ua[i] = wa[i]; ud[i] = wd[3-i]; end
 for (genvar p=0;p<4;p++) begin: g0 wire [31:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk) begin for (int b=0;b<4;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end else begin always_ff @(posedge clk) begin l <= ua[p]; m[ua[p]] <= ud[p]; m[wa[p]] <= wd[p]; end end end
 for (genvar p=3;p>=0;p--) begin: g1 always_ff @(posedge clk) begin if (wa[p] != ra) begin if (rst) begin m[ua[p]] <= s; for (int b=0;b<4;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; end end else begin s <= ~wd[p]; end m[ua[p]] <= wd[p]; if (we[p] && p != 1) begin k[p] <= k[p] + 1; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
