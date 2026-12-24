module sgd(input clk, input en, input [7:0] a, output reg [7:0] cnt, output reg [7:0] y); reg [7:0] d; always @(posedge clk) if (en) d <= a;
initial cnt = 0; always @(d) cnt = cnt + 1; always @(d) begin y = cnt; end endmodule
