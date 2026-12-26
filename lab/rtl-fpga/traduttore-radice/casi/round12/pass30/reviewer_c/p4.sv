module p4(input clk, input [11:0] a, input m, output reg [15:0] y);
 function [11:0] f(input [11:0] x); begin f[11:8] = x[3:0]; f[7:0] = x[11:4]; end endfunction
 always @(posedge clk) y <= f(a) + 16'd1;
endmodule
