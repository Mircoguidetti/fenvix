//C clk=2
module sub(input clk, input logic [3:0] en = 4'd9, output logic [7:0] q); always_ff @(posedge clk) q <= en; endmodule
module d2(input clk, output [7:0] z);
 logic [3:0] k = 4'd6; sub m2(.clk, .en(k), .q(z));
endmodule
