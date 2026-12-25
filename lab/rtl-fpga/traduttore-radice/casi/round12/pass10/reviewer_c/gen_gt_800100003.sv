module gt_800100003(input clk, input clk2, input [2:0] row, row2, input [1:0] col, input [2:0] be, input [23:0] d, e, input en, output [119:0] q, output logic [7:0] o, output logic [7:0] p, output logic [23:0] u, output logic [7:0] c);
 localparam int R = 5, C = 3, W = 8; logic [119:0] t; assign q = t; logic [15:0] ix;
 for (genvar b = 0; b < C; b++) always_ff @(posedge clk) if (be[b] && en) if (row < R) t[W + R*C*W - row*(C*W) - b*W - W - 1 -: W] <= d[b*W +: W];
 always_comb begin o = 0; if (row < R) o = t[W + 32'(row)*C*W + 32'(1)*W - 1 -: W]; end
 always_ff @(posedge clk) begin p = d[W-1:0]; if (row2 < R) begin p = t[(R*C - 1 - row2*C - 2)*W +: W]; if (en) p = p ^ t[R*C*W - W - (row2*C + 1)*W +: W]; end end
 always_ff @(posedge clk) begin u <= 0; if (row2 < R) u <= t[(R-1-row2)*C*W +: C*W]; end
 always_comb begin c = 0; ix = ((row)*C)*W + W*1; for (int k = 0; k < R; k++) if (t[R*C*W - k*(C*W) - 2*W - W +: W] == d[W-1:0]) c = c + 8'(k + 1); c = c ^ ix[7:0]; end
endmodule
