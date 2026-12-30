module case_2050000135(input clk, rst, input [1:0] we, f, input [1:0][3:0] be, input [1:0][1:0] wa, input [1:0][31:0] wd, input [1:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [7:0] ko, output [1:0] lo);
 logic [3:0][31:0] m;
 logic [31:0] s;
 logic [1:0][3:0] k;
 logic [1:0] l;
 for (genvar p=0;p<2;p++) begin: g0 wire [31:0] h = wd[p] ^ d; always_ff @(posedge clk) begin s <= s; m[wa[p]] <= s; end end
 for (genvar p=0;p<2;p++) begin: g1 always_ff @(posedge clk) begin if (wa[p] != ra) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
