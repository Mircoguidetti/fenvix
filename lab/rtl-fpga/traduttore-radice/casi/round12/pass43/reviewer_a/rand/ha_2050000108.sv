module case_2050000108(input clk, rst, input [2:0] we, f, input [2:0][1:0] be, input [2:0][1:0] wa, input [2:0][15:0] wd, input [1:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [11:0] ko, output [1:0] lo);
 logic [15:0] m [4];
 logic [15:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 for (genvar p=0;p<3;p++) begin: g0 always_ff @(posedge clk) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end
 for (genvar p=0;p<3;p++) begin: g1 always_ff @(posedge clk) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; m[wa[p]] <= s; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
