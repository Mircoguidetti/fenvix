// t - clk=2
module t(input clk, input [2:0] f, input [7:0] a,b, output reg [7:0] r); reg [7:0] x,y; always @* begin case(f[0]) 0:x=a; 1:x=~a; endcase case(f[1]) 0:y=b; 1:y=8'd0; endcase r=x+y; if(f[2]) r=r[7]?8'h00:r; end endmodule
