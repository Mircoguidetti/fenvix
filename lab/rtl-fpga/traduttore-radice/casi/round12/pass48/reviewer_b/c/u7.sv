// hamming secded 32, function generated masks, error injection, parity trees with ^ reductions and slices
module t(input clk, input [31:0] d, input [38:0] inj, input en, output reg [31:0] q, output reg se, de, output [6:0] sy);
  function automatic [38:0] enc(input [31:0] x); reg [38:0] c; integer i,k; begin c=0; k=0; for (i=1;i<39;i=i+1) if ((i&(i-1))!=0) begin c[i]=x[k]; k=k+1; end for (i=0;i<6;i=i+1) begin : p integer j; for (j=1;j<39;j=j+1) if (j[i] && j!=(1<<i)) c[1<<i]=c[1<<i]^c[j]; end c[0]=^c[38:1]; enc=c; end endfunction
  reg [38:0] cw; always @(posedge clk) if (en) cw <= enc(d) ^ inj;
  function [5:0] syn(input [38:0] c); integer j; begin syn=0; for (j=1;j<39;j=j+1) if (c[j]) syn = syn ^ j[5:0]; end endfunction
  assign sy = {^cw, syn(cw)}; wire [38:0] fx = sy[6] && sy[5:0]<39 ? cw ^ (39'b1 << sy[5:0]) : cw; integer a, b;
  always @(posedge clk) begin se <= sy[6]; de <= ~sy[6] & |sy[5:0]; b = 0; for (a=1;a<39;a=a+1) if (a & (a-1)) begin q[b] <= fx[a]; b = b+1; end end
endmodule
