module t(input clk, input [3:0] a,b, output reg [3:0] y,z,w); always @(a) y=a&b; always @(a or b) z=a&b; always @(b) begin w=a; end endmodule
