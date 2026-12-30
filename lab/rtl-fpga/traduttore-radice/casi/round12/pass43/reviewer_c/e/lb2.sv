// line buffer + 3x3 convolution window, tcm double buffered, ping-pong, with counters in one process
module conv3 #(parameter int W = 32, DW = 8, CH = 2) (input logic clk, rst_n, en, sof, input logic [CH-1:0][DW-1:0] px, input logic signed [2:0][2:0][DW-1:0] k, input logic kv, input logic [4:0] shift, output logic ov, output logic [CH-1:0][DW-1:0] o);
  logic [CH-1:0][DW-1:0] lb [2][W]; logic [$clog2(W)-1:0] x; logic [15:0] y; logic [2:0][2:0][CH-1:0][DW-1:0] win; logic signed [2:0][2:0][DW-1:0] kq [2]; logic pp; logic v1, v2, v3;
  logic signed [31:0] s1 [CH][3], s2 [CH];
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin x <= '0; y <= '0; pp <= '0; {v1, v2, v3} <= '0; end
    else begin
      if (kv) kq[~pp] <= k;
      if (sof) begin x <= '0; y <= '0; pp <= ~pp; end
      else if (en) begin if (x == W-1) begin x <= '0; y <= y + 1; end else x <= x + 1; end
      v1 <= en && y >= 2 && x >= 2; v2 <= v1; v3 <= v2;
    end
  end
  always_ff @(posedge clk) if (en) begin
    lb[0][x] <= px; lb[1][x] <= lb[0][x];
    for (int r = 0; r < 3; r++) begin win[r][2] <= win[r][1]; win[r][1] <= win[r][0]; end
    win[0][0] <= px; win[1][0] <= lb[0][x]; win[2][0] <= lb[1][x];
  end
  always_ff @(posedge clk) begin
    for (int c = 0; c < CH; c++) begin
      for (int r = 0; r < 3; r++) s1[c][r] <= $signed(kq[pp][r][0]) * $signed({1'b0, win[r][0][c]}) + $signed(kq[pp][r][1]) * $signed({1'b0, win[r][1][c]}) + $signed(kq[pp][r][2]) * $signed({1'b0, win[r][2][c]});
      s2[c] <= s1[c][0] + s1[c][1] + s1[c][2];
      o[c] <= (s2[c] >>> shift) < 0 ? '0 : (s2[c] >>> shift) > 255 ? '1 : DW'(s2[c] >>> shift);
    end
  end
  assign ov = v3;
endmodule
