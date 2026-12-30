module case_2050000214(input clk, rst, input [2:0] we, f, input [2:0][0:0] be, input [2:0][1:0] wa, input [2:0][7:0] wd, input [1:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [11:0] ko, output [1:0] lo);
 logic [7:0] m [4];
 logic [7:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 for (genvar p=2;p>=0;p--) begin: g0 always_ff @(posedge clk) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; k[p] <= k[p] + 1; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
