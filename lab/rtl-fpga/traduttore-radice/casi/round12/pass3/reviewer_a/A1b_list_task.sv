//C clk=2 
module l3(input clk,input [3:0] a,b,output reg [3:0] y); wire one=1'b1; task t; y=a+1; endtask always @(one) t; endmodule
