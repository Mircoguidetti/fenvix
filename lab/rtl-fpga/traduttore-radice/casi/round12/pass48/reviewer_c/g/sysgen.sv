// weight stationary array written with packed arrays and one clocked process for each row; psums with structs
module t #(parameter R = 32, C = 32) (input logic clk, rst_n, en, ld, input logic [R-1:0][7:0] a, input logic [C-1:0][7:0] wi, output logic [C-1:0][23:0] o, input logic zp_en, input logic signed [7:0] zp);
  logic signed [R-1:0][C-1:0][7:0] w, x; logic signed [R-1:0][C-1:0][23:0] s;
  for (genvar r = 0; r < R; r++) begin : gr
    always_ff @(posedge clk or negedge rst_n)
      if (!rst_n) begin w[r] <= '0; x[r] <= '0; s[r] <= '0; end
      else if (en) for (int c = 0; c < C; c++) begin
        if (ld) w[r][c] <= r == 0 ? wi[c] : w[(r == 0) ? 0 : r-1][c];
        x[r][c] <= c == 0 ? a[r] : x[r][(c == 0) ? 0 : c-1];
        s[r][c] <= (r == 0 ? 24'sd0 : $signed(s[(r == 0) ? 0 : r-1][c])) + ($signed(x[r][c]) - (zp_en ? $signed(zp) : 8'sd0)) * $signed(w[r][c]); end
  end
  assign o = s[R-1];
endmodule
