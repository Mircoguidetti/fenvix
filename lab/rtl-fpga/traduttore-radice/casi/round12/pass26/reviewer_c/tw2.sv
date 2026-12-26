module q #(parameter P = 1)(input [7:0] a, output y); assign y = (P - 4) < 0; endmodule
module tw2(input clk, input [7:0] a, output u, v); q #(3) a1(a, u); q #(32'd3) a2(a, v); endmodule
