module nj(input clk, c, input [7:0] a, b, output [7:0] o); wire [7:0] w; pullup p[7:0](w); assign o = w ^ a; endmodule
