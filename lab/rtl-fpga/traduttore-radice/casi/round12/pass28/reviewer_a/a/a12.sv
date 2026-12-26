//C clk=2
module a12(input clk, input [3:0] d, input [6:0] r, output logic [69:0] o, output logic [99:0] v);
 always_ff @(posedge clk) v <= {v[90:0], d, d, d[1]};
 assign o = v[r +: 70];
endmodule
