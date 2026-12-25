module c1(input a, output o); assign o = a; specify specparam T = 1; endspecify endmodule
module b(input clk, input x, output [2:0] o); wire o1; c1 u1(x, o1); assign o = {3{o1}}; endmodule
