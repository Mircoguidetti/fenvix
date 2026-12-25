module dd10_s(input [3:0] a, input [3:0] u = 4'd3, input n, output [3:0] b); assign b = a + u + n; endmodule
module dd10(input clk, input [3:0] a, output logic [3:0] q); wire [3:0] b; dd10_s x(.a(a), .b(b), .n()); always_ff @(posedge clk) q <= b; endmodule
