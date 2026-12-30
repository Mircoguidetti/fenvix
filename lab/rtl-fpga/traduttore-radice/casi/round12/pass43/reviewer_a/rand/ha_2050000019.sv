module case_2050000019(input clk, rst, input [3:0] we, f, input [3:0][1:0] be, input [3:0][1:0] wa, input [3:0][15:0] wd, input [1:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [15:0] ko, output [1:0] lo);
 logic [3:0][15:0] m;
 logic [15:0] s;
 logic [3:0][3:0] k;
 logic [1:0] l;
 logic [1:0] ua [4]; logic [15:0] ud [4]; always_comb for (int i=0;i<4;i++) begin ua[i] = wa[i]; ud[i] = wd[3-i]; end
 for (genvar p=0;p<4;p++) begin: g0 wire [15:0] h = wd[p] ^ d; always_ff @(posedge clk) begin if (we[p] & ~f[p]) begin if (we[p] && p != 1) begin s <= h; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= wd[p][8*b+:8]; l <= ua[p]; k[p] <= k[p] + 1; end m[ua[p]] <= ~h; for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end end
 for (genvar p=0;p<4;p++) begin: g1 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin m[ua[p]] <= ~wd[p]; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
