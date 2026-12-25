module v2a #(parameter R=32, C=32)(input clk, input [4:0] s [R], input [R-1:0] en, output logic [R-1:0] o [C]);
 logic [R-1:0] q [C]; always_comb for (int c=0;c<C;c++) for (int r=0;r<R;r++) q[c][r] = en[r] && s[r]==5'(c);
 always_ff @(posedge clk) for (int c=0;c<C;c++) o[c] <= q[c] & -q[c];
endmodule
