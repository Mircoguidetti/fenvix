// d13 a child that starts from another value in an initial with <=
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w; initial w <= 4'd2; s u(.clk(clk), .a(a), .q(w)); assign y = w; endmodule
