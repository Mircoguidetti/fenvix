module case_2050000005(input clk, rst, input [2:0] we, f, input [2:0][3:0] be, input [2:0][2:0] wa, input [2:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [11:0] ko, output [2:0] lo);
 logic [7:0][31:0] m;
 logic [31:0] s;
 logic [2:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<3;p++) begin: g0 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin if (we[p] && p != 1) begin if (we[p] && p != 1) begin m[wa[p]] <= wd[p]; l <= wa[p]; end for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end end
 for (genvar p=0;p<3;p++) begin: g1 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin if (be[p][0]) begin if (rst) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; m[wa[p]] <= (d + 32'(p)); for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end end end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
