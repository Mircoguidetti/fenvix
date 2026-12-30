module case_2050000121(input clk, rst, input [2:0] we, f, input [2:0][0:0] be, input [2:0][2:0] wa, input [2:0][7:0] wd, input [2:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [11:0] ko, output [2:0] lo);
 logic [7:0] m [8];
 logic [7:0] s;
 logic [2:0][3:0] k;
 logic [2:0] l;
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 for (genvar p=0;p<3;p++) begin: g0 if (p == 1) begin always_ff @(posedge clk) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end else begin always_ff @(posedge clk) begin s <= s; l <= wa[p]; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
