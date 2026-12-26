//C clk=2
module sub #(parameter W = 4)(input clk, input logic [W-1:0] en = W'(1), input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en != 0) q <= a; endmodule
module f3(input clk, input g, input [7:0] a, output [7:0] y, z);
 struct packed {logic [3:0] x, y;} t; always_ff @(posedge clk) t <= a; sub m1(.clk, .en(t.x), .a, .q(y)); logic [3:0] r; always_ff @(posedge clk) r <= a; sub m2(.clk, .en(r), .a, .q(z));
endmodule
