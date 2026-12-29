module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
assign w = {^a, ~&b, ~|a, |b, !a, &{a,b}}; always @(posedge clk) q <= a !== b;
endmodule
