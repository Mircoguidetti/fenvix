//C clk=2
module qs(input c, input [1:0] a, input en, output reg [1:0] y); always @(posedge c) if (en) y <= a; endmodule
module q_instarr(input clk, input [7:0] a, input [3:0] en, output [7:0] y); qs u[3:0](.c(clk), .a(a), .en(en), .y(y)); endmodule
