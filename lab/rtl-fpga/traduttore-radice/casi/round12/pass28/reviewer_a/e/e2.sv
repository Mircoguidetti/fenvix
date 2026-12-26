//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module mid(input clk, input rst, input [7:0] a, output logic [7:0] q); logic v = 0; always_ff @(posedge clk) v <= a[0]; sub s(.clk, .en(v), .a, .q); endmodule
module e2(input clk, input rst, input [7:0] a, output [7:0] y, z);
 mid m1(.clk, .rst, .a, .q(y)); mid m2(.clk, .rst, .a(~a), .q(z));
endmodule
