//C clk=2
module q_unpstream(input [31:0] d, output logic [7:0] y [4]); always_comb begin {>>{y}} = d; end endmodule
