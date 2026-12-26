//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module f7(input clk, input g, input [7:0] a, output [7:0] y, z);
 logic l, k; always_latch if (g) l = a[0]; sub m1(.clk, .en(l), .a, .q(y));  always_comb begin k = 0; if (g) k = a[1]; end sub m2(.clk, .en(k), .a, .q(z));
endmodule
