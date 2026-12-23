module fa7(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
reg [7:0] m [2:9]; function [7:0] f(input [3:0] k); f = m[k] + m[k + 1]; endfunction always @(posedge clk) begin m[d[3:0]] <= e; q <= f(i); end
endmodule
