module u2 #(parameter R=8, C=256)(input clk, input [C-1:0] a [R], input en, output logic [C-1:0] o [R]);
 always_comb for (int r=0;r<R;r++) for (int c=0;c<C;c++) o[r][c] = a[r][C-1-c] ^ en;
endmodule
