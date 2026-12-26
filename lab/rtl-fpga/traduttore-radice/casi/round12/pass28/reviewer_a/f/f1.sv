//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module f1(input clk, input g, input [7:0] a, output [7:0] y, z);
 sub m1(.clk, .en(1'b0), .a, .q(y)); sub m2(.clk, .en(), .a, .q(z));
endmodule
