module gt_800100001(input clk, input clk2, input [2:0] row, row2, input [1:0] col, input [2:0] be, input [14:0] d, e, input en, output [74:0] q, output logic [4:0] o, output logic [4:0] p, output logic [14:0] u, output logic [7:0] c);
 localparam int R = 5, C = 3, W = 5; logic [74:0] t; assign q = t; logic [15:0] ix;
 for (genvar b = 0; b < C; b++) always_ff @(posedge clk) if (be[b] && en) if (row < R) t[R*C*W - W - (row*C + b)*W +: W] <= d[b*W +: W] ^ e[b*W +: W];
 always_comb begin o = 0; if (row < R) o = t[32'(row)*C*W + 32'(2)*W +: W]; end
 always_comb begin p = 0; if (row2 < R) begin p = t[(R*C - 1 - row2*C - 1)*W + W - 1 -: W]; if (en) p = p ^ t[((R-1-row2)*C + (C-1-2))*W +: W]; end end
 always_ff @(posedge clk) begin u <= 0; if (row2 < R) u <= t[row2*C*W +: C*W]; end
 always_comb begin c = 0; ix = (R*C - 1 - row*C - 2)*W; for (int k = 0; k < R; k++) if (t[((R-1-k)*C + (C-1-1))*W + W - 1 -: W] == d[W-1:0]) c = c + 8'(k + 1); c = c ^ ix[7:0]; end
endmodule
