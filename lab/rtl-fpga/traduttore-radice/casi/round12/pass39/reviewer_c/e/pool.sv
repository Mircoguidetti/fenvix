// line buffer conv 3x3 window w/ BRAM, max pool, signed; window as mixed 2D
module pool #(parameter W=8,LN=16)(input clk, input rst, input iv, input signed [W-1:0] px, input signed [8:0][7:0] k, output logic signed [19:0] cv, output logic signed [W-1:0] mx, output logic ov);
 logic signed [W-1:0] lb [2][LN]; logic [3:0] x; logic [1:0] y; logic signed [W-1:0] w [3][4];
 assign w[2][0]=px; assign w[1][0]=lb[0][x]; assign w[0][0]=lb[1][x];
 always_ff @(posedge clk) if (iv) begin lb[0][x]<=px; lb[1][x]<=lb[0][x]; for (int r=0;r<3;r++) for (int c=0;c<3;c++) w[r][c+1]<=w[r][c]; end
 always_ff @(posedge clk) if (rst) begin x<=0;y<=0;ov<=0; end else begin ov<=iv&&y==2&&x>=2; if (iv) begin x<=x+1; if (&x && y!=2) y<=y+1; end end
 always_ff @(posedge clk) begin automatic logic signed [19:0] s='0; automatic logic signed [W-1:0] m=8'sh80; for (int r=0;r<3;r++) for (int c=0;c<3;c++) begin s+=w[r][c]*$signed(k[r*3+c]); if (w[r][c]>m) m=w[r][c]; end cv<=s; mx<=m; end
endmodule
