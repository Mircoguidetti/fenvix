// 32x32 output-stationary array with generate, one always_ff per cell, enable per row (clock enable), drain chain
module e02 #(parameter R = 32, C = 32) (input logic clk, rst_n, input logic [R-1:0] ren, input logic clr, drain, input logic signed [7:0] a [R], b [C], output logic signed [31:0] o [C]);
  logic signed [7:0] ah [R][C+1], bv [R+1][C]; logic signed [31:0] acc [R+1][C]; logic cl [R][C+1], dr [R][C+1];
  for (genvar r = 0; r < R; r++) begin : gr
    assign ah[r][0] = a[r], cl[r][0] = clr, dr[r][0] = drain;
    for (genvar c = 0; c < C; c++) begin : gc
      logic signed [15:0] m; assign m = ah[r][c] * bv[r][c];
      always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) begin ah[r][c+1] <= '0; bv[r+1][c] <= '0; acc[r+1][c] <= '0; cl[r][c+1] <= 0; dr[r][c+1] <= 0; end
        else if (ren[r]) begin ah[r][c+1] <= ah[r][c]; bv[r+1][c] <= bv[r][c]; cl[r][c+1] <= cl[r][c]; dr[r][c+1] <= dr[r][c];
          if (dr[r][c]) acc[r+1][c] <= acc[r][c]; else acc[r+1][c] <= (cl[r][c] ? 32'sd0 : acc[r+1][c]) + 32'(m); end
    end
  end
  for (genvar c = 0; c < C; c++) begin : gb assign bv[0][c] = b[c], acc[0][c] = '0, o[c] = acc[R][c]; end
endmodule
