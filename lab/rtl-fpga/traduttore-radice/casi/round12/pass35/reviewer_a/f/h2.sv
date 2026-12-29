module t(input a, input [3:0] b, input [2:0] c, output reg y); // reads b[i], function reads b[3]
function f(input x); f = x ^ b[3]; endfunction
always @* y=f(b[c[0]]); endmodule
