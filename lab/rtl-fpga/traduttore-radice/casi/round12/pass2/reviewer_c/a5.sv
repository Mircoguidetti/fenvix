module a5(input clk, input rst, input [3:0] a,b, input c, output reg [3:0] y);
 reg [3:0] q;
 always @(posedge clk or negedge rst) if (!rst) q<=0; else q<=a&b;
 assign y = q/q;
endmodule
