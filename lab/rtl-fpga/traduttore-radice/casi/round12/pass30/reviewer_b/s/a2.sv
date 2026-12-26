// t - clk=2
module t(input clk, input [1:0] op, input [7:0] a, b, output reg [7:0] y); reg [7:0] m; always @(*) begin if(op==0) m=a; else if(op==1) m=b; else if(op==2) m=a+b; else if(op==3) m=0; y=m>8'd100?8'd100:m; end endmodule
