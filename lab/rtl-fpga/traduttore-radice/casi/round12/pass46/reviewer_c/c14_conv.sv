// line buffers and a 3x3 window, with padding, stride, pooling
package cv; typedef logic signed [7:0] px_t; typedef px_t [2:0][2:0] win_t; endpackage
module c14 import cv::*; #(parameter W = 32, CH = 4) (input logic clk, rst_n, iv, input px_t [CH-1:0] d, input win_t [CH-1:0] k, input logic s2, output logic ov, output logic signed [21:0] y, output px_t [CH-1:0] mp);
  px_t [CH-1:0] lb [2][W]; logic [5:0] x; logic [9:0] row; win_t [CH-1:0] win; logic vq; logic [5:0] xq; logic [9:0] rq;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x <= 0; row <= 0; vq <= 0; end else begin vq <= iv; if (iv) if (x == W - 1) begin x <= 0; row <= row + 1; end else x <= x + 1; end
  always_ff @(posedge clk) if (iv) begin
    lb[row[0]][x[4:0]] <= d; xq <= x; rq <= row;
    for (int c = 0; c < CH; c++) begin
      for (int r = 0; r < 3; r++) begin win[c][r][0] <= win[c][r][1]; win[c][r][1] <= win[c][r][2]; end
      win[c][2][2] <= d[c]; win[c][1][2] <= lb[~row[0]][x[4:0]][c]; win[c][0][2] <= lb[row[0]][x[4:0]][c];
    end
  end
  logic signed [21:0] acc; logic signed [15:0] pr [CH][3][3];
  always_comb begin acc = '0; for (int c = 0; c < CH; c++) for (int r = 0; r < 3; r++) for (int q = 0; q < 3; q++) begin
    pr[c][r][q] = $signed(win[c][r][q]) * $signed(k[c][r][q]); if ((xq >= 2 || q > 1 - int'(xq)) && (rq >= 2 || r > 1 - int'(rq))) acc += pr[c][r][q]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= 0; y <= 0; end else begin ov <= vq && (!s2 || !(xq[0] | rq[0])); if (vq) y <= acc; end
  always_ff @(posedge clk) for (int c = 0; c < CH; c++) begin automatic px_t m; m = win[c][0][0]; foreach (win[,r,q]) if ($signed(win[c][r][q]) > $signed(m)) m = win[c][r][q]; mp[c] <= m; end
endmodule
