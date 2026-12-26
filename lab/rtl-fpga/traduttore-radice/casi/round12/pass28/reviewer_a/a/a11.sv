//C clk=2
module a11(input clk, input [2:0] i, input [3:0] d, input [6:0] r, output logic [8:0] o, output logic [99:0] v);
 always_ff @(posedge clk) v <= {v[90:0], d, i, d[1:0]};
 assign o = v[r +: 9];
endmodule
