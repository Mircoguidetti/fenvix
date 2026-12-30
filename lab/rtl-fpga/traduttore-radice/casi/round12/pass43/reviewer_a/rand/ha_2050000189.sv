module case_2050000189(input clk, rst, input [2:0] we, f, input [2:0][3:0] be, input [2:0][1:0] wa, input [2:0][31:0] wd, input [1:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [11:0] ko, output [1:0] lo);
 logic [31:0] m [4];
 logic [31:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<3;p++) begin: g0 always_ff @(posedge clk) begin if (rst) begin if (wa[p] != ra) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end end
 for (genvar p=2;p>=0;p--) begin: g1 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin if (we[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; m[wa[p]] <= ~wd[p]; m[wa[p]] <= wd[p]; end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
