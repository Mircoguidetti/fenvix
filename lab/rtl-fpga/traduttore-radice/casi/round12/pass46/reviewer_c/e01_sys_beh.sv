// 64x64 systolic array in one always_ff with packed grids, weights loaded by row, accumulators at the bottom
module e01 #(parameter R = 64, C = 64) (input logic clk, rst_n, en, wl, input logic [$clog2(R)-1:0] wr, input logic [C-1:0][7:0] wd, input logic signed [R-1:0][7:0] a, input logic [$clog2(C)-1:0] rs, output logic signed [23:0] y, output logic signed [C-1:0][23:0] bot);
  logic signed [R-1:0][C-1:0][7:0] w, x; logic signed [R-1:0][C-1:0][23:0] p;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin w <= '0; x <= '0; p <= '0; end
    else begin
      if (wl) w[wr] <= wd;
      if (en) for (int r = 0; r < R; r++) for (int c = 0; c < C; c++) begin
        x[r][c] <= c == 0 ? a[r] : x[r][c-1];
        p[r][c] <= (r == 0 ? 24'sd0 : $signed(p[r-1][c])) + 24'($signed(w[r][c]) * $signed(c == 0 ? a[r] : x[r][c-1]));
      end
    end
  assign bot = p[R-1], y = $signed(p[R-1][rs]);
endmodule
