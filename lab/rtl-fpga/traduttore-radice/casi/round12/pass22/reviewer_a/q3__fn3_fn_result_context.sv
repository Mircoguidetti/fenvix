// fn3 fn result context
module t(input [7:0] a, b, output [15:0] g, h); function automatic signed [7:0] f(input [7:0] x); return x; endfunction assign g = f(a) * f(b); assign h = 16'({{8{a[7]}}, a} * {{8{b[7]}}, b}); endmodule
