module t(input clk, input [3:0] a,b, output reg [3:0] y,z); reg [3:0] s; always @(a or b or s) begin s=a+b; y=s; end always @(s) z=s+a; endmodule
