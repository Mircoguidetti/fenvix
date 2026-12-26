//C clk=2
module a13(input clk, input [3:0] d, output logic [69:0] o, output logic [8:0] p, output logic [99:0] v);
 always_ff @(posedge clk) v <= {v[90:0], d, d, d[1]};
 assign o = v[40 +: 70]; assign p = v[95 +: 9];
endmodule
