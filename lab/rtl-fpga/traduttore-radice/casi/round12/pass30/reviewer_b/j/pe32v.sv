// t - clk=2
module t(input clk, input [31:0] r, output reg [9:0] y); integer i; always @* begin y=10'd32; for(i=31;i>=0;i=i-1) if(r[i]) y=i==20?21:i; end endmodule
