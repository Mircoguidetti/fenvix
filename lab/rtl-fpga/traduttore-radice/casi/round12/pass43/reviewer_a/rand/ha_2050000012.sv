module case_2050000012(input clk, rst, input [1:0] we, f, input [1:0][3:0] be, input [1:0][2:0] wa, input [1:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [7:0] ko, output [2:0] lo);
 logic [7:0][31:0] m;
 logic [31:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 logic [2:0] ua [2]; logic [31:0] ud [2]; always_comb for (int i=0;i<2;i++) begin ua[i] = wa[i]; ud[i] = wd[1-i]; end
 for (genvar p=0;p<2;p++) begin: g0 wire [31:0] h = wd[p] ^ d; always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin k[p] <= k[p] + 1; end end end
 for (genvar p=0;p<2;p++) begin: g1 always_ff @(posedge clk) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); l <= ua[p]; if (we[p] && p != 1) begin if (rst) begin for (int b=0;b<4;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; m[wa[p]] <= wd[p]; for (int b=0;b<4;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
