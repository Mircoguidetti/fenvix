//# s5
function automatic int f(input int x); return x + 1; endfunction
module t (input clk, input [15:0] a, output [15:0] o); assign o = f(a);
function automatic int f(input int x); return x + 2; endfunction endmodule
