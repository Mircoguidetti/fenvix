module s(input [3:0] a, output logic [7:0] b); assign b[3:0] = ~a; endmodule
module t(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] y; s u(.a(d[3:0]), .b(y)); always_ff @(posedge clk) q <= y; endmodule
