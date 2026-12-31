module t #(parameter K=7,C=64)(input clk, rst, v, input signed [7:0] px, input signed [K-1:0][K-1:0][7:0] w, output logic signed [23:0] y);
 logic signed [7:0] lb [K-1][C]; logic [5:0] x; logic signed [7:0] win [K][K]; logic signed [23:0] s;
 always_ff @(posedge clk) if (rst) x<=0; else if (v) begin x<=x+1; for (int r=0;r<K-1;r++) lb[r][x] <= r==0?px:lb[r-1][x]; for (int r=0;r<K;r++) begin for (int c=1;c<K;c++) win[r][c]<=win[r][c-1]; win[r][0] <= r==0?px:lb[r-1][x]; end end
 always_comb begin s='0; for (int r=0;r<K;r++) for (int c=0;c<K;c++) s += win[r][c]*$signed(w[r][c]); end always_ff @(posedge clk) y<=s; endmodule
