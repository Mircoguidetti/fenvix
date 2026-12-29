import "DPI-C" function int foo(input int x);
module t(input logic clk, input logic [7:0] a, output logic [7:0] y); always @(posedge clk) y <= a; endmodule
