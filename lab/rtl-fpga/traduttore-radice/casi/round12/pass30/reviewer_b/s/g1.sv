// t - clk=2
module t(input clk, input [1:0] op, input inv, input [7:0] a, b, output reg [7:0] y); always @(*) begin case(op) 0: y=a+b; 1: y=a-b; 2: y=a&b; 3: y=a^b; endcase if(inv) y=~y; end endmodule
