module t(input a, input [3:0] b, input [3:0] c, output reg y, output reg [1:0] v); // the process writes v[0], the function reads v[1]
function f(input x); f = x ^ v[1]; endfunction
always @* begin v[0]=a; y=f(b[0]); end always @* v[1]=c[0]; endmodule
