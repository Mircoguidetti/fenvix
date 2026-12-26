//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module mid(input clk, input logic e = 1'b0, input [7:0] a, output logic [7:0] q); wire w = e; sub s(.clk, .en(w), .a, .q); endmodule
module f9(input clk, input g, input [7:0] a, output [7:0] y, z);
 mid m1(.clk, .e(g & a[0]), .a, .q(y)); mid m2(.clk, .a, .q(z));
endmodule
