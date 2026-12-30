`ifndef N
`define N 32
`endif
module nxt(input logic clk, rst, en, input logic [`N-1:0][`N-1:0] hit, input logic [7:0] a, b, output logic [15:0] y);
 logic [`N-1:0][`N-1:0][15:0] q, d;
 always_comb begin d = q; for (int r = 0; r < `N; r++) for (int c = 0; c < `N; c++) begin if (hit[r][c]) d[r][c] = d[r][c] + 1; if (en) d[r][c] = d[r][c] >> 1; end end
 always_ff @(posedge clk) if (rst) q <= '0; else q <= d; assign y = q[a][b]; endmodule
module nxu(input logic clk, rst, en, input logic [`N-1:0][`N-1:0] hit, input logic [7:0] a, b, output logic [15:0] y);
 logic [15:0] q [`N][`N], d [`N][`N];
 always_comb begin d = q; for (int r = 0; r < `N; r++) for (int c = 0; c < `N; c++) begin if (hit[r][c]) d[r][c] = d[r][c] + 1; if (en) d[r][c] = d[r][c] >> 1; end end
 always_ff @(posedge clk) if (rst) q <= '{default:'0}; else q <= d; assign y = q[a][b]; endmodule
