module pe(input logic clk, input logic signed [7:0] a, w, input logic signed [23:0] s, output logic signed [7:0] ao, output logic signed [23:0] so);
 always_ff @(posedge clk) begin ao<=a; so<=s+a*w; end endmodule
module t(input logic clk, input logic [3:0][7:0] a, w, output logic [3:0][23:0] y);
 logic signed [7:0] h [0:3][0:4]; logic signed [23:0] v [0:4][0:3];
 for (genvar r=0;r<4;r++) begin assign h[r][0]=a[r]; assign v[0][r]=0;
  for (genvar c=0;c<4;c++) if ((r+c)%2) pe u(clk,h[r][c],w[c],v[r][c],h[r][c+1],v[r+1][c]);
   else begin always_ff @(posedge clk) begin h[r][c+1]<=h[r][c]; v[r+1][c] <= v[r][c]+h[r][c]*$signed(w[c]); end end
  assign y[r]=v[4][r]; end endmodule