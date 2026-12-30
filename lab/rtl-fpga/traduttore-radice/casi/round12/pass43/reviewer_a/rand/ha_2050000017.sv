module case_2050000017(input clk, rst, input [2:0] we, f, input [2:0][3:0] be, input [2:0][1:0] wa, input [2:0][31:0] wd, input [1:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [11:0] ko, output [1:0] lo);
 logic [31:0] m [4];
 logic [31:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 for (genvar p=0;p<3;p++) begin: g0 always_ff @(posedge clk) begin if (f[p]) begin m[wa[p]] <= ~wd[p]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end if (we[p] && p != 1) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; k[p] <= k[p] + 1; end else begin if (wa[p] != ra) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; m[wa[p]] <= ~wd[p]; end if (we[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end l <= wa[p]; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
