//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module e3(input clk, input rst, input [7:0] a, output [7:0] y, z);
 logic [1:0] v; always_ff @(posedge clk) if (rst) v <= 0; else v <= a; 
 sub m1(.clk, .en(v[0]), .a, .q(y)); sub m2(.clk, .en(v[1]), .a(~a), .q(z));
endmodule
