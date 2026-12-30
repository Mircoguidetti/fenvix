module case_2050000205(input clk, rst, input [3:0] we, f, input [3:0][3:0] be, input [3:0][2:0] wa, input [3:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [15:0] ko, output [2:0] lo);
 logic [31:0] m [8];
 logic [31:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 for (genvar p=3;p>=0;p--) begin: g0 wire [31:0] h = wd[p] ^ d; always_ff @(posedge clk) begin if (be[p][0]) begin if (we[p] && p != 1) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][7:0] + 8'(b); end if (we[(p+1)%4]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end else begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end else begin s <= ~h; if (we[p]) begin l <= wa[p]; end end l <= wa[p]; for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= d[7:0]; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
