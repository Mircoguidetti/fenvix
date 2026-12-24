module sge(input clk, input en, input [7:0] a, output reg [7:0] cnt); reg [7:0] d; always @(posedge clk) if (en) d <= a;
initial cnt = 0; always @(d) cnt = cnt + d; endmodule
