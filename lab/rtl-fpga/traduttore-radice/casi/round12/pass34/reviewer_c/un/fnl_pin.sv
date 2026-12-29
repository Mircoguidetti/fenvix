module rr(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
function automatic [3:0] ff(input [3:0] x); logic [3:0] y; if (x[0]) y = x; return y; endfunction
rr u9(ff(a), q);
endmodule
