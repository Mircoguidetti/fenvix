// t - clk=2
module t(input clk, input [3:0] f, input [7:0] a, output reg [7:0] y); always @(*) case(f) 0,1,2,3:y=a; 4,5:y=~a; 6,7,8:y=a<<1; 9:y=1; 10,11,12,13:y=2; 14,15:y=0; endcase endmodule
