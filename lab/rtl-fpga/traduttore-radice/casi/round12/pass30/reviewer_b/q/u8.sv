// t - clk=2
module t(input clk, input [2:0] op, input [15:0] a, b, input inv, output reg [15:0] y); reg [15:0] m; always @(*) begin case(op) 0: m=a^0; 1: m=a^1; 2: m=a^2; 3: m=a^3; 4: m=a^4; 5: m=a^5; 6: m=a^6; 7: m=a^7; endcase if(inv) y=~m; else y=m; end endmodule
