// t - clk=2
module t(input clk, input [511:0] r, output reg [9:0] y); integer i; always @* begin y=10'd512; for(i=511;i>=0;i=i-1) if(r[i]) y=i; end endmodule
