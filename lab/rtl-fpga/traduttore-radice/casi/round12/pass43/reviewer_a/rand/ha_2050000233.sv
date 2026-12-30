module case_2050000233(input clk, rst, input [1:0] we, f, input [1:0][0:0] be, input [1:0][1:0] wa, input [1:0][7:0] wd, input [1:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [7:0] ko, output [1:0] lo);
 logic [7:0] m [4];
 logic [7:0] s;
 logic [1:0][3:0] k;
 logic [1:0] l;
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<2;p++) begin: g0 always_ff @(posedge clk or posedge rst) begin automatic logic [7:0] t = wd[p]; if (f[p]) t = t + 1; m[wa[p]] <= t; if (rst) begin k[p] <= 0; end else begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
