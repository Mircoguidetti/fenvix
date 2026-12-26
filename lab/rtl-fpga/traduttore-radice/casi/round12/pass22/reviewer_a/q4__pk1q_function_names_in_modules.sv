// pk1q function names in modules vs unit
function automatic [7:0] f(input [7:0] x); return x + 1; endfunction
module t(input [7:0] a, output [7:0] g, h); function automatic [7:0] f(input [7:0] x); return x + 2; endfunction assign g = f(a) + $unit::f(a); assign h = a + a + 3; endmodule
