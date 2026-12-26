// t - clk=2
module t(input clk, input [1:0] op, input [7:0] a, b, output reg [7:0] y, output reg z, n); always @(*) begin case(op) 0: y=a+b; 1: y=a-b; 2: y=a&b; 3: y=a^b; endcase z=(y==0); n=y[7]; if(z) n=0; end endmodule
