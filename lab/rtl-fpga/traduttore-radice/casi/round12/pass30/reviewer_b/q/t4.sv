// t - clk=2
module t(input clk, input [1:0] op, input [15:0] a, b, output reg [15:0] y); reg [15:0] r; always_comb begin case(op) 0: r=a+b; 1: r=a-b; 2: r=a&b; 3: r=a|b; default: r=0; endcase if(r[15]) y=16'h7fff; else y=r; end endmodule
