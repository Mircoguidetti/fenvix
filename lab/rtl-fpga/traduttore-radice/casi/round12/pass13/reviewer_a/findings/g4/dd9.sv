module dd9_s #(parameter A = 0)(input [3:0] a, output [31:0] b); generate if (A) assign b = a + A; else assign b = {a, 1'b1}; endgenerate endmodule
module dd9(input clk, input [3:0] a, output logic [31:0] q); wire [31:0] b [0:3]; dd9_s #(.A(1'b1)) u[3:0](.a(a), .b(b)); defparam x.A = 3; wire [31:0] y; dd9_s x(a, y); always_ff @(posedge clk) q <= b[1] + y; endmodule
