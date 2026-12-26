//C clk=2 
// round12/hunt/sensitivity/sn_iff_alias.sv sn_iff_alias
module case_1627003016(input clk, input e, f, input [4:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge clk iff e or posedge c2 iff f) q <= q + d; endmodule

