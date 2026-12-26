//# nocast
module t(input clk, input [15:0] d, input [15:0] acc, output [15:0] o, output [15:0] q); 
function [15:0] f(input signed [15:0] a, input [15:0] b); f = b + $signed(a >>> 2); endfunction
localparam [15:0] K = f(-5, 9); assign q = K ^ d; assign o = f(d, acc); endmodule
