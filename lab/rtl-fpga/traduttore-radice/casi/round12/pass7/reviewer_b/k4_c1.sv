//C clk=2
module c1(input clk, input [7:0] a, output logic [7:0] y); chandle h; import "DPI-C" function int foo(int x); always_ff @(posedge clk) y <= a; endmodule
