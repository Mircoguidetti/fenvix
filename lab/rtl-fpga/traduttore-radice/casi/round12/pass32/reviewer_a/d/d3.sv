// d3 the output of the circuit
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output reg [3:0] y); initial y = 4'd2; s u(.clk(clk), .a(a), .q(y)); endmodule
