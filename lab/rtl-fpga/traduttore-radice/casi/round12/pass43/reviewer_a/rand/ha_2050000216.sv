module case_2050000216(input clk, rst, input [2:0] we, f, input [2:0][1:0] be, input [2:0][1:0] wa, input [2:0][15:0] wd, input [1:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [11:0] ko, output [1:0] lo);
 logic [15:0] m [4];
 logic [15:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 for (genvar p=2;p>=0;p--) begin: g0 always_ff @(posedge clk) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end
 for (genvar p=0;p<3;p++) begin: g1 wire [15:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; k[p] <= k[p] + 1; end end end else begin always_ff @(posedge clk or posedge rst) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); if (rst) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end m[wa[p]] <= wd[p]; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
