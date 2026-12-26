// fn1b default args
module t(input [7:0] a, output [15:0] g, h); function automatic [15:0] f(input [7:0] x, input signed [3:0] y = -1); return x + y; endfunction assign g = f(a); assign h = 16'(a) + 15; endmodule
