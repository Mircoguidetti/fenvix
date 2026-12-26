//C clk=2
module sub(input clk, input logic [3:0] en = 4'd9, output logic [7:0] q); always_ff @(posedge clk) q <= en; endmodule
module mid(input clk, input logic [3:0] e2 = 4'd6, output logic [7:0] q); sub s(.clk, .en(e2), .q); endmodule
module c9(input clk, input [7:0] a, output [7:0] y, z);
 logic [3:0] r; always_ff @(posedge clk) r <= a; mid m1(.clk, .e2(r), .q(y)); mid m2(.clk, .q(z));
endmodule
