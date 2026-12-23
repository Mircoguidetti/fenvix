module t(input clk, input [3:0] d, input en, output reg [3:0] q); localparam [3:0] P = 4'bz01x; function [3:0] f(input [3:0] a); f = a[0] ? P : a; endfunction
 always @(posedge clk) q <= f(d) ; endmodule
