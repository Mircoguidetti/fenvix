// fn1 default args
module t(input [7:0] a, output [15:0] g, h); function automatic [15:0] f(input [7:0] x, input signed [3:0] y = -1, input [3:0] z = y); return {x, y, z}; endfunction assign g = f(a); assign h = {a, 8'hff}; endmodule
