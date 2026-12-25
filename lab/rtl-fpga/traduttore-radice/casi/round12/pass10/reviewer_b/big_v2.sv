module v2 #(parameter R=64, C=64)(input clk, input [5:0] s [R], input [R-1:0] en, output logic [R-1:0] o [C]);
 logic [R-1:0] q [C]; always_comb for (int c=0;c<C;c++) for (int r=0;r<R;r++) q[c][r] = en[r] && s[r]==6'(c);
 always_ff @(posedge clk) for (int c=0;c<C;c++) o[c] <= q[c] & -q[c];
endmodule
