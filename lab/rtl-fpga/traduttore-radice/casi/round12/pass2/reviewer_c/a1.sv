module a1(input clk, input [3:0] a,b, input c, output reg [3:0] y, output reg [3:0] z);
 reg [3:0] acc;
 always @* begin y = acc + 1; acc = b; z = acc; end
endmodule
