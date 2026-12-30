module u4 #(parameter N = 4)(input clk, rst, en, input signed [N-1:0][7:0] x, input [7:0] sel, output logic signed [31:0] y);
 logic signed [N-1:0][7:0] lb [3]; logic signed [8:0][7:0] w [N]; logic signed [N-1:0][31:0] s; logic [7:0] c;
 always_ff @(posedge clk) if (rst) begin c <= 0; end else if (en) begin c <= c == N-1 ? 0 : c + 1; lb[0] <= x; lb[1] <= lb[0]; lb[2] <= lb[1]; w[c][sel % 9] <= x[0]; 
  for (int i = 0; i < N; i++) begin automatic logic signed [31:0] a = 0; for (int r = 0; r < 3; r++) for (int k = -1; k <= 1; k++) if (i + k >= 0 && i + k < N) a += $signed(lb[r][i+k]) * $signed(w[i][r*3+k+1]); s[i] <= a > 32'sd127 ? 127 : a < -32'sd128 ? -128 : a; end end
 assign y = s[c];
endmodule
