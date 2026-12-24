module v_condfn(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [7:0] cnt;
function [7:0] f(input [7:0] x); begin cnt = cnt + x; f = cnt; end endfunction
always @(posedge clk) begin q <= a ? f(d) : f(8'd1); p <= cnt; end
endmodule
