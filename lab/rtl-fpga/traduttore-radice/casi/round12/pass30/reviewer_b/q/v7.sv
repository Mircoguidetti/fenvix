// t - clk=2
module t(input clk, input [1:0] op, input [15:0] a, b, input inv, output reg [15:0] y); reg [15:0] m; always @(*) begin case(op) 2'b00: m=a; 2'b01: m=b; 2'b10: m=a>>1; 2'b11: m=16'd0; endcase if(inv) y=~m; else y=m; end endmodule
