module p6(input clk, c, input [7:0] a, b, output [7:0] o); wire [7:0] w; pullup p(w[0]); assign o = w ^ a; endmodule
