module case_2050000145(input clk, rst, input [3:0] we, f, input [3:0][3:0] be, input [3:0][2:0] wa, input [3:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [15:0] ko, output [2:0] lo);
 logic [31:0] m [8];
 logic [31:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<4;p++) begin: g0 wire [31:0] h = wd[p] ^ d; always_ff @(posedge clk) begin m[wa[p]] <= h; end end
 for (genvar p=0;p<4;p++) begin: g1 always_ff @(posedge clk) begin if (we[p]) begin if (be[p][0]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; m[wa[p]] <= d; m[wa[p]] <= d; end end else begin if (we[(p+1)%4]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end if (f[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
