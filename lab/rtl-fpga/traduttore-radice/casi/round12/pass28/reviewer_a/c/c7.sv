//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); initial q = 5; always_ff @(posedge clk) if (en) q <= a; endmodule
module c7(input clk, input [7:0] a, output [7:0] y, z, output logic r);
 sub s0(.clk(clk), .a(a), .q(y)); always_ff @(posedge clk) r <= a[0]; sub s1(.clk(clk), .en(r), .a(a), .q(z));
endmodule
