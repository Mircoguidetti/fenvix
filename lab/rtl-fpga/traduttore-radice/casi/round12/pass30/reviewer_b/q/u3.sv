// t - clk=2
module t(input clk, input [1:0] op, input [15:0] a, b, input inv, output reg [15:0] y); reg [15:0] m; always @(*) begin case(op) 0: m=a+0; 1: m=a+1; 2: m=a+2; 3: m=a+3; endcase y=m[15]?16'h7fff:m; end endmodule
