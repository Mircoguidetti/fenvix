// n6 function arg shadow of module var with same name used in default
module t(input [7:0] a, output [7:0] g, h); logic [7:0] x; assign x = a + 1; function automatic [7:0] f(input [7:0] y, input [7:0] x = x); return x + y; endfunction assign g = f(a); assign h = a + a + 1; endmodule
