module case_2050000132(input clk, rst, input [2:0] we, f, input [2:0][3:0] be, input [2:0][2:0] wa, input [2:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [11:0] ko, output [2:0] lo);
 logic [31:0] m [8];
 logic [31:0] s;
 logic [2:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<3;p++) begin: g0 wire [31:0] h = wd[p] ^ d; always_ff @(posedge clk or posedge rst) begin automatic logic [31:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; if (rst) begin k[p] <= 0; end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end end
 for (genvar p=0;p<3;p++) begin: g1 if (p == 1) begin always_ff @(posedge clk) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end else begin always_ff @(posedge clk) begin m[wa[p]] <= d; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
