// line buffer and window for a convolution, registers shifted in loops, packed window through a function
module g3 #(parameter N=64)(input clk, rst, en, input [7:0] px, input signed [8:0][7:0] k, output logic signed [23:0] y, output logic [23:0] mx);
 logic [7:0] lb [2][N]; logic [2:0][2:0][7:0] w; logic [2:0][2:0][7:0] wq;
 function automatic logic signed [23:0] mac(input logic [2:0][2:0][7:0] a, input logic signed [8:0][7:0] k); mac='0; for (int i=0;i<3;i++) for (int j=0;j<3;j++) mac += $signed({1'b0,a[i][j]})*$signed(k[i*3+j]); endfunction
 always_ff @(posedge clk) if (rst) begin for (int i=0;i<2;i++) for (int j=0;j<N;j++) lb[i][j]<='0; w<='0; end else if (en) begin
  for (int j=N-1;j>0;j--) begin lb[0][j]<=lb[0][j-1]; lb[1][j]<=lb[1][j-1]; end lb[0][0]<=px; lb[1][0]<=lb[0][N-1];
  for (int i=0;i<3;i++) for (int j=2;j>0;j--) w[i][j]<=w[i][j-1]; w[0][0]<=px; w[1][0]<=lb[0][N-1]; w[2][0]<=lb[1][N-1]; y<=mac(w,k); end
 always_comb begin mx='0; foreach (w[i,j]) if (24'(w[i][j])>mx) mx=24'(w[i][j]); end
endmodule
