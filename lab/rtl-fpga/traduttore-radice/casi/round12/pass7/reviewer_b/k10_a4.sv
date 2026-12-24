//C clk=2
module a4(input clk, input [7:0] a, output logic [7:0] y); specify specparam tpd = 1.2; (clk => y) = tpd; endspecify always_ff @(posedge clk) y <= a; endmodule
