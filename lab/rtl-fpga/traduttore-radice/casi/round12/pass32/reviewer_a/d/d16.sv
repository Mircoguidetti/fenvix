// d16 a struct
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); struct packed {logic [1:0] h, l;} w; initial w.h = 2'b10; s u(.clk(clk), .a(a), .q(w)); assign y = w; endmodule
