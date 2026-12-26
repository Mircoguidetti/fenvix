// t - clk=2
module t(input clk, input [63:0] r, output reg [9:0] y); integer i; always @* begin y=10'd64; for(i=63;i>=0;i=i-1) if(r[i]) y=i; end endmodule
