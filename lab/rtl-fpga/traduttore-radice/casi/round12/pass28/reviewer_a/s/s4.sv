//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); assign q = en ? a : 0; endmodule
module s4(input clk, input g, input [7:0] a, output logic [7:0] y); logic r; initial r = 0; wire [7:0] t; always_ff @(posedge clk) r <= g; sub m1(.clk, .en(r), .a, .q(y)); endmodule
