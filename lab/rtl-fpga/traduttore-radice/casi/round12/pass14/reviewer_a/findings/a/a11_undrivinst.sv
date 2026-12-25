module s(input [3:0] a, output [3:0] b, output c); assign b = ~a; endmodule
module t(input clk, input [7:0] d, output logic [7:0] q); wire x; wire [3:0] y; s u(.a(d[3:0]), .b(y), .c(x)); always_ff @(posedge clk) q <= {x,3'b0,y}; endmodule
