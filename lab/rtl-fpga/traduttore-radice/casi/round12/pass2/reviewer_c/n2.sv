module n2(input clk, input rst, input [3:0] a,b, input c, output [3:0] y, output reg [3:0] q);
 always @(posedge clk or negedge rst) if (!rst) q<=0; else q<=a&b;
 assign y = (q&a)/(q&a);
endmodule
