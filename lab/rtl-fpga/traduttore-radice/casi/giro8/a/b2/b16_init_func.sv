module b16_init_func(input clk, input a, input [3:0] d, output reg [3:0] q);
function [3:0] f(input [3:0] x); f = ~x; endfunction
reg [3:0] t = f(4'd3); always @(posedge clk) begin if (a) t <= d; q <= t; end
endmodule
