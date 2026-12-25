module u1 #(parameter R=16, C=128)(input clk, input [C-1:0] a [R], input en, output logic [R-1:0] o [C]);
 always_ff @(posedge clk) if (en) for (int r=0;r<R;r++) for (int c=0;c<C;c++) o[c][r] <= a[r][c];
endmodule
