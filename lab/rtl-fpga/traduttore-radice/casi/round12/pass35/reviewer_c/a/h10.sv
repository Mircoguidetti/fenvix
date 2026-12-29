module t(input [7:0] a, output logic [1:0] y); function [1:0] f(input [1:0] x); f = x ^ a[1:0]; endfunction always @* begin for (int i=1;i<2;i++) y = f(a[2*i +: 2]); end endmodule
