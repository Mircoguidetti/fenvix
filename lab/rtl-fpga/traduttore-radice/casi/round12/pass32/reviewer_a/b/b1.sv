// b1 task in initial and in a moving list
module t(input clk, input a, b, input [3:0] c, output reg [3:0] o); task set(input [3:0] v); o = v + 1; endtask wire w = a ^ b; initial set(4'd3); always @(w) set(c); endmodule
