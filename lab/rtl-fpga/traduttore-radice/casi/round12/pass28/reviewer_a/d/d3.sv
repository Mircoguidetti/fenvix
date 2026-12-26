//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module mid(input clk, input logic en = 1'b0, input [7:0] a, output logic [7:0] q); sub s(.clk, .en(en), .a, .q); endmodule
module d3(input clk, input [7:0] a, output [7:0] z);
 mid m2(.clk, .a, .q(z));
endmodule
