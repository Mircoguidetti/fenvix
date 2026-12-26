// t - clk=2
module t(input clk, input [2:0] f3, input [7:0] a, output reg [7:0] y); reg [7:0] tk; always @(*) begin case(f3) 0:tk=a; 1:tk=~a; 4,5:tk=a+1; 6,7:tk=a-1; 2,3:tk=0; endcase tk=tk^8'h55; y=tk; end endmodule
