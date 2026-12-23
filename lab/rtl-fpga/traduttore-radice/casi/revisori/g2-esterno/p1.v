module t(input clk, input [1:0] s, input [15:0] x, output [15:0] z); reg [15:0] m;
 function [15:0] ap(input [15:0] p, input [15:0] n, input [1:0] st); integer k; for (k=0;k<2;k=k+1) ap[k*8 +: 8] = st[k] ? n[k*8 +: 8] : p[k*8 +: 8]; endfunction
 always @(posedge clk) m <= ap(m, x, s); assign z = m;  endmodule
