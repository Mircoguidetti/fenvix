module case_2050000163(input clk, rst, input [3:0] we, f, input [3:0][1:0] be, input [3:0][2:0] wa, input [3:0][15:0] wd, input [2:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [15:0] ko, output [2:0] lo);
 logic [15:0] m [8];
 logic [15:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<4;p++) begin: g0 wire [15:0] h = wd[p] ^ d; always_ff @(posedge clk) begin m[wa[p]] <= s; end end
 for (genvar p=3;p>=0;p--) begin: g1 wire [15:0] h = wd[p] ^ d; always_ff @(posedge clk) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; if (we[p]) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); l <= wa[p]; if (wa[p] != ra) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
