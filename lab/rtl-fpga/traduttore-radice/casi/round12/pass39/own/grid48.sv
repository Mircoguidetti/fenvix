module grid48 #(parameter R=48,C=48,A=32)(input clk, input rst, input signed [R-1:0][7:0] a, input signed [C-1:0][7:0] w, input wl, output logic signed [C-1:0][A-1:0] y);
 logic signed [7:0] h [R][C+1]; logic signed [7:0] wt [R+1][C]; logic signed [A-1:0] v [R+1][C];
 for (genvar r=0;r<R;r++) assign h[r][0]=a[r]; for (genvar c=0;c<C;c++) begin assign wt[0][c]=w[c]; assign v[0][c]='0; assign y[c]=v[R][c]; end
 for (genvar r=0;r<R;r++) for (genvar c=0;c<C;c++) always_ff @(posedge clk) if (rst) begin h[r][c+1]<='0; v[r+1][c]<='0; end else begin h[r][c+1]<=h[r][c]; if (wl) wt[r+1][c]<=wt[r][c]; v[r+1][c]<=v[r][c]+h[r][c]*wt[r+1][c]; end
endmodule
