module t3 #(parameter N = 4)(input clk, rst_n, en, clr, input signed [N-1:0][7:0] a, w, input [7:0] r, output logic [N-1:0][23:0] q);
 logic signed [N-1:0][7:0] ah [N], wv [N]; logic signed [N-1:0][23:0] acc [N];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ah <= '{default:'0}; wv <= '{default:'0}; acc <= '{default:'0}; end else if (en) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin
  ah[i][j] <= j == 0 ? a[i] : ah[i][j-1]; wv[i][j] <= i == 0 ? w[j] : wv[i-1][j]; acc[i][j] <= (clr ? 24'sd0 : $signed(acc[i][j])) + $signed(j == 0 ? a[i] : ah[i][j-1]) * $signed(i == 0 ? w[j] : wv[i-1][j]); end
 assign q = acc[r % N];
endmodule
