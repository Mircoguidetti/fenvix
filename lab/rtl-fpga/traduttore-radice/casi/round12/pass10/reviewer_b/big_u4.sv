module u4 #(parameter R=8, C=256)(input clk, input [R-1:0][C-1:0] a, input en, output logic [R-1:0][C-1:0] o);
 always_comb for (int r=0;r<R;r++) for (int c=0;c<C;c++) o[r][c] = a[r][C-1-c] ^ en;
endmodule
