// top=t
module t(input clk, input [7:0] a, b, input [1:0] s, output [8:0] x, output [7:0] y, output reg [7:0] m, output reg p); function [8:0] add; input [7:0] u,v; input c; reg [8:0] t; integer k; begin t[0]=c; for (k=0;k<8;k=k+1) begin add[k]=u[k]^v[k]^t[k]; t[k+1]=(u[k]&v[k])|(t[k]&(u[k]|v[k])); end add[8]=t[8]; end endfunction
 assign x=add(a,b,s[0]); assign y=add(b,a,1'b1); always @* begin casex ({s,a[7]}) 3'b0x1: m=a; 3'b1x0: m=b; 3'b111: m=a&b; default: m=8'h0; endcase p=1'b0; if (a===8'hzz) p=1'b1; else if (a==?8'b1?0?1?0?) p=1'b1; end endmodule
