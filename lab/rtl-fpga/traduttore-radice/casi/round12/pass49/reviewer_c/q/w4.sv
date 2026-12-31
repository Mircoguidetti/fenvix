//C w4 clk=2
module w4(input clk, input [7:0][3:0][128:0] f, input [2:0] s, input [1:0] t, input e, output logic [128:0] o, output logic z, output logic y); logic [128:0] p; always_ff @(posedge clk) begin if (e) p <= f[s][t]; z <= p == o; o <= p; y <= p > {1'b1, 128'd5}; end endmodule
