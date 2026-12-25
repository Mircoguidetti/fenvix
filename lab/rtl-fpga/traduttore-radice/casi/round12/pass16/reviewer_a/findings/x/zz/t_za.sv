module t_za(input clk, input [3:0] a, output o); assign o = a === {4{1'bz}}; endmodule
