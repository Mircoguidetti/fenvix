//C clk=2
module sub(input clk, input logic [3:0] en = 4'd9, output logic [7:0] q); always_ff @(posedge clk) q <= en; endmodule
module mid(input clk, input logic [3:0] e2 = 4'd6, output logic [7:0] q); sub s(.clk, .en(e2), .q); endmodule
module d1(input clk, output [7:0] z);
 mid m2(.clk, .q(z));
endmodule
