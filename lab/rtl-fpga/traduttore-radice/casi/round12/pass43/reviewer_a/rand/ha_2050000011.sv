module case_2050000011(input clk, rst, input [2:0] we, f, input [2:0][0:0] be, input [2:0][2:0] wa, input [2:0][7:0] wd, input [2:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [11:0] ko, output [2:0] lo);
 logic [7:0] m [8];
 logic [7:0] s;
 logic [2:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<3;p++) begin: g0 wire [7:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; s <= ~h; end end else begin always_ff @(posedge clk) begin m[wa[p]] <= wd[p]; if (we[(p+1)%3]) begin s <= wd[p]; end end end end
 for (genvar p=2;p>=0;p--) begin: g1 always_ff @(posedge clk) begin if (f[p]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
