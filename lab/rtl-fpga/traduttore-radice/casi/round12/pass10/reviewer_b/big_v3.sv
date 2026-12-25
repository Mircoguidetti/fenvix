module v3 #(parameter R=32, C=64)(input clk, input [C-1:0] a [R], input [R-1:0] en, output logic [R-1:0] o [C]);
 always_comb for (int c=0;c<C;c++) for (int r=0;r<R;r++) if (en[r]) o[c][r] = a[r][c]; else o[c][r] = ^a[r][3:0];
endmodule
