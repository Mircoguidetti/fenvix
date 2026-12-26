//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module e5(input clk, input rst, input [7:0] a, output [7:0] y, z);
 logic v; always_ff @(posedge clk) v <= a[2];
 sub m1(.clk, .en(a[0] & a[1]), .a, .q(y)); sub m2(.clk, .en(v), .a(~a), .q(z));
endmodule
