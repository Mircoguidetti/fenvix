module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
function [7:0] f; input [7:0] x; reg [7:0] y; integer i; begin y=x; for (i=0;i<4;i=i+1) y={y[6:0],y[7]^y[2]}; f=y; end endfunction always @(posedge clk) begin g<=f(g[7:0]^a); h<=f(f(b)); end
endmodule
