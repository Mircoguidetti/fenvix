// multi-dim memories and line buffer 3x3 conv, wide shift reg via concatenation
module t #(parameter X=5)(input clk, rst, vin, input [7:0] px, output reg vout, output reg signed [12:0] o, output reg [7:0] med);
  reg [7:0] lb [0:1][0:X-1]; reg [7:0] win [0:2][0:2]; reg [2:0] c, r; integer i,j; reg signed [12:0] acc;
  function signed [3:0] k(input integer a, input integer b); k = (a==1&&b==1) ? 4 : (a==1||b==1) ? -1 : 0; endfunction
  function [7:0] m3(input [7:0] a,b,c); m3 = a>b ? (b>c?b:(a>c?c:a)) : (a>c?a:(b>c?c:b)); endfunction
  always @(posedge clk) begin vout <= 0; if (rst) begin c<=0; r<=0; end else if (vin) begin c <= c==X-1 ? 0 : c+1; if (c==X-1) r <= r==7 ? 7 : r+1;
      lb[0][c]<=px; lb[1][c]<=lb[0][c]; for (i=0;i<3;i=i+1) for (j=0;j<2;j=j+1) win[i][j]<=win[i][j+1]; win[2][2]<=px; win[1][2]<=lb[0][c]; win[0][2]<=lb[1][c]; vout <= r>=2 && c>=2; end end
  always @* begin acc=0; for (i=0;i<3;i=i+1) for (j=0;j<3;j=j+1) acc = acc + k(i,j)*$signed({1'b0,win[i][j]}); end
  always @(posedge clk) begin o<=acc; med <= m3(m3(win[0][0],win[0][1],win[0][2]),m3(win[1][0],win[1][1],win[1][2]),m3(win[2][0],win[2][1],win[2][2])); end
endmodule
