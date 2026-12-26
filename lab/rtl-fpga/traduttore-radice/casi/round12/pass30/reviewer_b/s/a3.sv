// t - clk=2
module t(input clk, input s, input [7:0] a, b, output reg [7:0] y); reg [7:0] m; always @(*) begin if(s) m=a; if(!s) m=b; if(m[7]) y=~m+1; else y=m; end endmodule
