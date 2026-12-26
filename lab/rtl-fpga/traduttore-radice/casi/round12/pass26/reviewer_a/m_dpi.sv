module dpi(input clk, input [7:0] a, output logic [7:0] q); import "DPI-C" function int foo(input int x); always_ff @(posedge clk) q <= a; endmodule
