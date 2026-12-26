module s(input [3:0] cfg, output [3:0] y); assign y = ~cfg; endmodule
module t(input clk, input [11:0] a, input [7:0] b, output reg [7:0] q, output [3:0] y);
wire [11:0] cfg = a; always @(posedge clk) q <= cfg[15:8] + b;
s u(4'd3, y);
endmodule
