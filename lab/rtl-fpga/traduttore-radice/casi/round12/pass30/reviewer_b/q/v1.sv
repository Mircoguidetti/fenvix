// t - clk=2
module t(input clk, input [1:0] op, input [15:0] a, b, output reg [15:0] y); reg [15:0] r; always_comb begin case(op) 2'b00: r=a+b; 2'b01: r=a-b; 2'b10: r=a&b; 2'b11: r=a|b; endcase if(r[15]) y=16'h7fff; else y=r; end endmodule
