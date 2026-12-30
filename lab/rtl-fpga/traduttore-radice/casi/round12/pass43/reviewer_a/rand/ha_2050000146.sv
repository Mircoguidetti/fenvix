module case_2050000146(input clk, rst, input [3:0] we, f, input [3:0][1:0] be, input [3:0][1:0] wa, input [3:0][15:0] wd, input [1:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [15:0] ko, output [1:0] lo);
 logic [15:0] m [4];
 logic [15:0] s;
 logic [3:0][3:0] k;
 logic [1:0] l;
 for (genvar p=0;p<4;p++) begin: g0 wire [15:0] h = wd[p] ^ d; always_ff @(posedge clk) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end
 for (genvar p=0;p<4;p++) begin: g1 wire [15:0] h = wd[p] ^ d; always_ff @(posedge clk or posedge rst) begin automatic logic [15:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; if (rst) begin k[p] <= 0; end else begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
