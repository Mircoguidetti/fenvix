// t - clk=2
module t(input clk, input [1:0] op, input [7:0] a, b, output reg [7:0] y); reg [7:0] t; always @(*) begin case(op) 2'd0: t=a+b; 2'd1: t=a-b; 2'd2: t=a&b; 2'd3: t=a^b; endcase if(t>8'd200) t=8'd200; y=t; end endmodule
