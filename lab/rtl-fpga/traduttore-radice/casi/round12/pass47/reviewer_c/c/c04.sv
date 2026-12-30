// line buffer conv window with tensor memory, 3D arrays of structs, address generator with nested loops
package cv; typedef struct packed { logic signed [7:0] v; logic nz; } px_t; typedef px_t [2:0][2:0] win_t; endpackage
module c04 import cv::*; #(parameter int W = 28, CH = 4) (input logic clk, rst, iv, input logic signed [CH-1:0][7:0] px, input logic signed [2:0][2:0][7:0] k, output logic ov, output logic signed [CH-1:0][19:0] y, output win_t w0, output logic [4:0] xo);
  px_t lb [2][W][CH]; win_t w [CH]; logic [$clog2(W)-1:0] x; logic [1:0] row; logic hd, v1;
  always_ff @(posedge clk) begin v1 <= 0;
    if (rst) begin x <= 0; row <= 0; hd <= 0; end
    else if (iv) begin
      for (int c = 0; c < CH; c++) begin automatic px_t p = '{v: $signed(px[c]), nz: px[c] != 0};
        for (int r = 0; r < 3; r++) for (int q = 0; q < 2; q++) w[c][r][q] <= w[c][r][q+1];
        w[c][2][2] <= p; w[c][1][2] <= lb[hd][x][c]; w[c][0][2] <= lb[!hd][x][c]; lb[!hd][x][c] <= p; end
      if (x == W-1) begin x <= 0; hd <= !hd; if (row != 2) row <= row + 1; end else x <= x + 1;
      v1 <= row == 2 && x >= 2; end
    ov <= v1; if (v1) for (int c = 0; c < CH; c++) begin automatic logic signed [19:0] s = 0; for (int r = 0; r < 3; r++) for (int q = 0; q < 3; q++) if (w[c][r][q].nz) s += w[c][r][q].v * $signed(k[r][q]); y[c] <= s; end end
  assign w0 = w[0]; assign xo = x;
endmodule
