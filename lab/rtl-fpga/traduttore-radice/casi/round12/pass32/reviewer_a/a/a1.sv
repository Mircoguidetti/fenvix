// a1 task called by an initial and by a list
module t(input clk, input [3:0] a, output reg [3:0] o); task set(input [3:0] v); o = v + 1; endtask initial set(4'd3); always @(a) set(a); endmodule
