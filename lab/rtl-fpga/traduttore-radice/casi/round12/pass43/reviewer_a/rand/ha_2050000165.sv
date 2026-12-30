module case_2050000165(input clk, rst, input [3:0] we, f, input [3:0][0:0] be, input [3:0][2:0] wa, input [3:0][7:0] wd, input [2:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [15:0] ko, output [2:0] lo);
 logic [7:0] m [8];
 logic [7:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<4;p++) begin: g0 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); s <= (d + 8'(p)); end end end
 for (genvar p=0;p<4;p++) begin: g1 always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin if (we[(p+1)%4]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; end else begin if (we[p] & ~f[p]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end else begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end end if (we[p]) begin m[wa[p]] <= (d + 8'(p)); end if (f[p]) begin if (f[p]) begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); k[p] <= k[p] + 1; end else begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); if (we[p] && p != 1) begin l <= wa[p]; m[wa[p]] <= (d + 8'(p)); end else begin for (int b=0;b<1;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; s <= wd[p]; l <= wa[p]; end end end end end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
