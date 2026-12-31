// conv line buffer with windows, signed, saturating
package cp; localparam int DW = 8, CW = 6; typedef logic signed [DW-1:0] px_t; typedef logic signed [CW-1:0] cf_t; typedef px_t [2:0][2:0] win_t; typedef cf_t [2:0][2:0] ker_t;
 function automatic logic signed [DW-1:0] sat(input logic signed [19:0] x, input logic [2:0] s); logic signed [19:0] r; r = (x + (20'sd1 <<< s >>> 1)) >>> s; if (r > 127) return 8'sd127; if (r < -128) return -8'sd128; return r[DW-1:0]; endfunction endpackage
module d06 import cp::*; #(parameter int W = SIZE)(input logic clk, rst_n, en, input px_t px, input ker_t k, input logic [2:0] sh, output px_t y, output logic vo);
  px_t lb [2][W]; win_t w; logic [$clog2(W)-1:0] col; logic [2:0] row; logic signed [19:0] acc; logic v1;
  always_ff @(posedge clk) if (en) begin lb[0][col] <= px; lb[1][col] <= lb[0][col]; for (int r = 0; r < 3; r++) begin w[r][2] <= w[r][1]; w[r][1] <= w[r][0]; end w[0][0] <= px; w[1][0] <= lb[0][col]; w[2][0] <= lb[1][col]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin col <= 0; row <= 0; v1 <= 0; vo <= 0; end else begin v1 <= en && row >= 2 && col >= 2; vo <= v1; if (en) begin col <= col == W-1 ? '0 : col + 1'b1; if (col == W-1 && row != '1) row <= row + 1'b1; end end
  always_comb begin acc = '0; foreach (w[r, c]) acc += w[r][c] * k[r][c]; end
  always_ff @(posedge clk) y <= sat(acc, sh);
endmodule
