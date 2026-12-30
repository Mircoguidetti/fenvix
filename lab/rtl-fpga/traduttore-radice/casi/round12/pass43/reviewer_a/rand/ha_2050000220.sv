module case_2050000220(input clk, rst, input [3:0] we, f, input [3:0][0:0] be, input [3:0][1:0] wa, input [3:0][7:0] wd, input [1:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [15:0] ko, output [1:0] lo);
 logic [7:0] m [4];
 logic [7:0] s;
 logic [3:0][3:0] k;
 logic [1:0] l;
 for (genvar p=0;p<4;p++) begin: g0 always_ff @(posedge clk) begin if (we[p] && p != 1) begin s <= d; end else begin if (we[p] & ~f[p]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; if (we[p] && p != 1) begin s <= wd[p]; s <= wd[p]; if (wa[p] != ra) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
