module top(input clk, input clk2, input [3:0] a, output logic [3:0] q, output [3:0] y);
 always_ff @(posedge clk) q <= {q[2:0], clk2};
 assign y = clk ? a : q;
endmodule
