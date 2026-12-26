module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
int n; function automatic logic f(input logic q, inout int c); c=c+1; return q; endfunction always_comb begin n=0; y=0; if (a[0] && f(a[1],n)) y=1; if (b[0] || f(b[1],n)) y=y+2; y[31:16]=n; end always_comb begin r=(a[0]&a[1])+2*(b[0]|b[1]); r[31:16]=a[0]+!b[0]; end

endmodule
