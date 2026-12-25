module c3(input clk, input le, input [3:0] d, output reg [3:0] lq, lqn); always @(le or d) begin if (le) lq = d; lqn = ~lq; end endmodule
