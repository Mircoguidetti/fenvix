// pt1 signed out to wide
module sub(input signed [3:0] p, output signed [3:0] o); assign o = p; endmodule
module t(input [7:0] a, output [15:0] g, h); sub u(a[3:0], g); assign h = {{12{a[3]}}, a[3:0]}; endmodule
