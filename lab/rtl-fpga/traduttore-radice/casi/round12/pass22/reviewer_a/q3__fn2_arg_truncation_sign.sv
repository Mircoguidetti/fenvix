// fn2 arg truncation sign
module t(input [7:0] a, output [15:0] g, h); function automatic signed [15:0] f(input signed [3:0] x); return x; endfunction assign g = f(a); assign h = {{12{a[3]}}, a[3:0]}; endmodule
