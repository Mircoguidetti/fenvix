// conv window: 5 line buffers of 256 pixels, 5x5 window shift registers, 25 multipliers signed, adder tree in a function, relu and max pooling
module t14 #(parameter W = 256, K = 5) (input logic clk, rst, v, input logic signed [7:0] px, input logic signed [K*K-1:0][7:0] w, output logic signed [23:0] y, output logic [7:0] q, output logic vo);
  logic signed [7:0] lb [K-1][W], win [K][K]; logic [$clog2(W)-1:0] c; logic signed [23:0] s; logic signed [7:0] mx;
  always_ff @(posedge clk) if (rst) begin c <= 0; vo <= 0; end else if (v) begin c <= c == W - 1 ? 0 : c + 1; lb[0][c] <= px; for (int i = 1; i < K-1; i++) lb[i][c] <= lb[i-1][c];
     for (int i = 0; i < K; i++) begin for (int j = 0; j < K-1; j++) win[i][j] <= win[i][j+1]; win[i][K-1] <= i == 0 ? px : lb[i-1][c]; end vo <= c >= K - 1; end
  always_comb begin s = '0; mx = win[0][0]; for (int i = 0; i < K; i++) for (int j = 0; j < K; j++) begin s += win[i][j] * $signed(w[i*K+j]); if (win[i][j] > mx) mx = win[i][j]; end end
  always_ff @(posedge clk) begin y <= s < 0 ? '0 : s; q <= mx; end
endmodule
