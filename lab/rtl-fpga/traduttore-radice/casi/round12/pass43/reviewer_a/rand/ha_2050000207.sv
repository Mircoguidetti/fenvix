module case_2050000207(input clk, rst, input [1:0] we, f, input [1:0][3:0] be, input [1:0][2:0] wa, input [1:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [7:0] ko, output [2:0] lo);
 logic [31:0] m [8];
 logic [31:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<2;p++) begin: g0 wire [31:0] h = wd[p] ^ d; always_ff @(posedge clk) begin l <= wa[p]; end end
 for (genvar p=0;p<2;p++) begin: g1 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin m[wa[p]] <= (d + 32'(p)); if (we[(p+1)%2]) begin if (f[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; s <= wd[p]; end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; m[wa[p]] <= wd[p]; end end end end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
