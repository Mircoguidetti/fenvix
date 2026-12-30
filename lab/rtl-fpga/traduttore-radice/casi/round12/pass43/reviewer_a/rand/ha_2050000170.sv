module case_2050000170(input clk, rst, input [3:0] we, f, input [3:0][3:0] be, input [3:0][2:0] wa, input [3:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [15:0] ko, output [2:0] lo);
 logic [31:0] m [8];
 logic [31:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<4;p++) begin: g0 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin s <= wd[p]; end end end
 for (genvar p=3;p>=0;p--) begin: g1 if (p == 1) begin always_ff @(posedge clk) begin s <= (d + 32'(p)); k[p] <= k[p] + 1; s <= wd[p]; end end else begin always_ff @(posedge clk) begin if (be[p][0]) begin k[p] <= k[p] + 1; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; k[p] <= k[p] + 1; end if (we[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end else begin l <= wa[p]; end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
