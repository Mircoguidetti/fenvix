module g9 #(parameter R=3,C=3)(input clk, input signed [7:0] in [R], output logic signed [17:0] y [C], input signed [7:0] w [C]);
 logic signed [7:0] h [R][C+1]; logic signed [17:0] v [R+1][C];
 always_comb begin for (int r=0;r<R;r++) h[r][0]=in[r]; for (int c=0;c<C;c++) begin v[0][c]='0; y[c]=v[R][c]; end end
 always_ff @(posedge clk) for (int r=0;r<R;r++) for (int c=0;c<C;c++) begin h[r][c+1]<=h[r][c]; v[r+1][c]<=v[r][c]+h[r][c]*w[c]; end
endmodule
