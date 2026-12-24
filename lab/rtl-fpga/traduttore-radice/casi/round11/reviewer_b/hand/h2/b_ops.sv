//C clk=2
module b_ops(input [7:0] a, input [7:0] b, output [15:0] o); assign o = {a -> b, a <-> b, a !=? 8'b1x1x_x0x0, &a, ~|b, ~^a, ^~b, !a, a && b, a || !b, a == b, a >= b, 1'(a + b), 2'(a), |(a & ~b)}; endmodule
