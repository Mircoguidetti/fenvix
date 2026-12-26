// pt2 signed in from wide
module sub(input signed [15:0] p, output [15:0] o); assign o = p; endmodule
module t(input signed [7:0] a, output [15:0] g, h, g1, h1); sub u(a, g); assign h = {{8{a[7]}}, a}; sub v(a[7:0], g1); assign h1 = {8'b0, a}; endmodule
