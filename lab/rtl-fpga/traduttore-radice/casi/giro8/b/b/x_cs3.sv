module x_cs3(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [7:0] cnt, x;
function [7:0] f(input [7:0] z); begin cnt = cnt + z; f = cnt; end endfunction
always_comb begin cnt = 0; x = f(d) - f(g[7:0]); end
always @(posedge clk) begin q <= x; p <= cnt; end
endmodule
