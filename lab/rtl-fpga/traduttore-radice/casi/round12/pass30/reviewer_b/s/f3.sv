// t - clk=2
module t(input clk, input [1:0] f, input [7:0] a, output reg [7:0] y); always @(*) case(f) 0:y=a; 1,2:y=~a; 3:y=0; endcase endmodule
