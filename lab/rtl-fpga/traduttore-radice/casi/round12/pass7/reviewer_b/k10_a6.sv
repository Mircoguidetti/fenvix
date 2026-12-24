//C clk=2
module a6(input clk, input [7:0] a, output logic [7:0] y); specparam tpd = 5; always_ff @(posedge clk) y <= a; endmodule
