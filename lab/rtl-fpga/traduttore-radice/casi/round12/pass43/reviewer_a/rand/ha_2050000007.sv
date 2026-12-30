module case_2050000007(input clk, rst, input [1:0] we, f, input [1:0][0:0] be, input [1:0][2:0] wa, input [1:0][7:0] wd, input [2:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [7:0] ko, output [2:0] lo);
 logic [7:0] m [8];
 logic [7:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<2;p++) begin: g0 if (p == 1) begin always_ff @(posedge clk) begin m[wa[p]] <= ~wd[p]; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; s <= wd[p]; end end else begin always_ff @(posedge clk) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); if (be[p][0]) begin m[wa[p]] <= ~wd[p]; end end end end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
