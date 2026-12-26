// t - clk=2
module t(input clk, input op, input [15:0] a, b, input inv, output reg [15:0] y); reg [15:0] m; always @(*) begin case(op) 1'b0: m=a; 1'b1: m=b; endcase y=inv?~m:m; end endmodule
