module case_2050000196(input clk, rst, input [1:0] we, f, input [1:0][1:0] be, input [1:0][2:0] wa, input [1:0][15:0] wd, input [2:0] ra, input [15:0] d, output [15:0] q, output [15:0] so, output [7:0] ko, output [2:0] lo);
 logic [15:0] m [8];
 logic [15:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<2;p++) begin: g0 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin l <= wa[p]; end end end
 for (genvar p=1;p>=0;p--) begin: g1 always_ff @(posedge clk) begin if (be[p][0]) begin if (wa[p] != ra) begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end else begin m[wa[p]] <= s; k[p] <= k[p] + 1; end end else begin for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end if (we[p]) begin s <= (d + 16'(p)); for (int b=0;b<2;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
