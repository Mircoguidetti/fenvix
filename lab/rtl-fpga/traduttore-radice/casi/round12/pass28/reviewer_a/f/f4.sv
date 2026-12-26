//C clk=2
module sub(input clk, input logic en = 1'b1, output logic [7:0] q); always_ff @(posedge en) q <= q + 1; endmodule
module f4(input clk, input g, input [7:0] a, output [7:0] y, z);
 logic r; always_ff @(posedge clk) r <= a[0]; sub m1(.clk, .en(r), .q(y)); wire w = g & a[1]; sub m2(.clk, .en(w), .q(z));
endmodule
