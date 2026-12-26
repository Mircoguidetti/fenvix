// t - clk=2
module t(input clk, input [7:0] a, input [3:0] e, output reg [7:0] y, output reg [3:0] k); reg [7:0] t; integer i; always @* begin t=a; k=0; for(i=0;i<8;i=i+1) if(!t[7] && k<e) begin t=t<<1; k=k+1; end y=t; end endmodule
