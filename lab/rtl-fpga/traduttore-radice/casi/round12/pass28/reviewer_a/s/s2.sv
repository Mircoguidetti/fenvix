//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module s2(input clk, input g, input [7:0] a, output [7:0] y, z); wire w = g; logic r = 1; always_ff @(posedge clk) r <= g; sub m1(.clk, .en(w), .a, .q(y)); sub m2(.clk, .en(r), .a, .q(z)); endmodule
