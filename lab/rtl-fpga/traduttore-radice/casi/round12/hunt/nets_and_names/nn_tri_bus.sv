module td(input e, input [7:0] d, output [7:0] y); assign y = e ? d : 8'hzz; endmodule
module nn_tri_bus(input clk, input [1:0] s, input [7:0] a, b, output [7:0] q); wire [7:0] w; td u0(s == 0, a, w), u1(s == 1, b, w), u2(s == 2, a ^ b, w), u3(s == 3, 8'h5a, w); assign q = w; endmodule
