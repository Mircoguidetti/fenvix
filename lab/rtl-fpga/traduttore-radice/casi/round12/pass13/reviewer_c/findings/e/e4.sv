module e4s(input clk, en, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff en) q <= d; endmodule
module e4(input clk, input en, f, input [7:0] a, output [7:0] y, output logic [7:0] z);
  wire c2 = clk; e4s u(.clk(c2), .en, .d(a), .q(y));
  always_ff @(posedge clk iff en or posedge c2 iff f) z <= z + a;
endmodule
