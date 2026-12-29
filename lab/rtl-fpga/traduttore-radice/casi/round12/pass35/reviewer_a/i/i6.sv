module t(input clk, input [2:0] n, input [2:0] k, input [9:0] d, output reg y); wire [9:2] v=d; function f(input [2:0] a,b); f=v[a+b]; endfunction always @(posedge clk) y<=f(n,k); endmodule
