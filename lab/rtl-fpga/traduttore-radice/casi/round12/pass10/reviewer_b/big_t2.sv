module t2 #(parameter R=128, C=128)(input clk, input [C-1:0] a [R], input [R-1:0] en, output logic [R-1:0] o [C]);
 logic [R-1:0] t [C]; // transpose, one bit at a time
 always_comb for (int r=0;r<R;r++) for (int c=0;c<C;c++) t[c][r] = a[r][c] & en[r];
 always_ff @(posedge clk) o <= t;
endmodule
