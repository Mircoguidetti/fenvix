module t(input a, input [3:0] b, input [3:0] c, output reg y);
function f(input x); f = x ^ b[3]; endfunction
always @* y=f(b[0]); endmodule
