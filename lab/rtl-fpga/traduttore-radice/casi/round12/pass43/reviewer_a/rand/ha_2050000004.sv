module case_2050000004(input clk, rst, input [1:0] we, f, input [1:0][0:0] be, input [1:0][2:0] wa, input [1:0][7:0] wd, input [2:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [7:0] ko, output [2:0] lo);
 logic [7:0][7:0] m;
 logic [7:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 logic [2:0] ua [2]; logic [7:0] ud [2]; always_comb for (int i=0;i<2;i++) begin ua[i] = wa[i]; ud[i] = wd[1-i]; end
 for (genvar p=0;p<2;p++) begin: g0 always_ff @(posedge clk) begin if (we[p] && p != 1) begin s <= d; for (int b=0;b<1;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end if (wa[p] != ra) begin for (int b=0;b<1;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; end m[ua[p]] <= d; end end
 for (genvar p=0;p<2;p++) begin: g1 wire [7:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk) begin for (int b=0;b<1;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; if (rst) begin if (be[p][0]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end if (we[p] && p != 1) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end end end else begin always_ff @(posedge clk) begin m[ua[p]] <= s; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
