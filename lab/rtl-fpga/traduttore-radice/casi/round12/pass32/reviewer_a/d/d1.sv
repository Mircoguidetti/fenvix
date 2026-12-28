// d1 b19 with begin end and a value
module s(input clk, input [3:0] a, output logic [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w; initial begin w = 4'd2; end s u(.clk(clk), .a(a), .q(w)); assign y = w; endmodule
