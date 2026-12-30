module case_2050000201(input clk, rst, input [2:0] we, f, input [2:0][0:0] be, input [2:0][1:0] wa, input [2:0][7:0] wd, input [1:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [11:0] ko, output [1:0] lo);
 logic [7:0] m [4];
 logic [7:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 for (genvar p=0;p<3;p++) begin: g0 wire [7:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk) begin k[p] <= k[p] + 1; if (we[p] && p != 1) begin l <= wa[p]; end else begin if (be[p][0]) begin l <= wa[p]; end else begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; k[p] <= k[p] + 1; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end if (we[p] & ~f[p]) begin if (be[p][0]) begin m[wa[p]] <= d; end end else begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end end else begin always_ff @(posedge clk) begin m[wa[p]] <= (d + 8'(p)); k[p] <= k[p] + 1; s <= s; end end end
 for (genvar p=0;p<3;p++) begin: g1 wire [7:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk) begin if (we[p]) begin if (we[p]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end end else begin always_ff @(posedge clk) begin m[wa[p]] <= d; if (we[p]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end if (we[(p+1)%3]) begin m[wa[p]] <= (d + 8'(p)); for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
