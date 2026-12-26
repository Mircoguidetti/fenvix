//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); assign q = en ? a : 8'd0; endmodule
module mid(input clk, input logic e, input [7:0] a, output logic [7:0] q); sub s(.clk, .en(e), .a, .q); endmodule
module e6(input clk, input g, input [7:0] a, output [7:0] y, z);
 logic v; always_ff @(posedge clk) v <= a[2];
 mid m1(.clk, .e(g & a[0]), .a, .q(y)); mid m2(.clk, .e(v), .a, .q(z));
endmodule
