// next state of a grid in packed vectors: a cell reads again what it has written, only under its own condition
module oa(input clk, rst, input [127:0] en, clr, input [127:0][7:0] a, w, input [7:0] r, c, output logic [31:0] y); logic [127:0][127:0][31:0] q, d;
 always_comb begin d = q; for (int i=0;i<128;i++) for (int j=0;j<128;j++) if (en[i] & clr[j]) begin d[i][j] = a[i] * w[j]; d[i][j] = d[i][j] + q[i][j]; end end
 always_ff @(posedge clk) if (rst) q <= '0; else q <= d; assign y = q[r][c]; endmodule
module ob(input clk, rst, input [127:0] en, clr, input [127:0][7:0] a, w, input [7:0] r, c, output logic [31:0] y); logic [127:0][127:0][31:0] q, d;
 always_comb begin d = q; for (int i=0;i<128;i++) for (int j=0;j<128;j++) begin d[i][j] = a[i] * w[j]; if (en[i]) d[i][j] = d[i][j] + q[i][j]; else if (clr[j]) d[i][j] = 0; end end
 always_ff @(posedge clk) if (rst) q <= '0; else q <= d; assign y = q[r][c]; endmodule
