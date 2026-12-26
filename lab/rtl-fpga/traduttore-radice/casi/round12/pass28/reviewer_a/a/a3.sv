//C clk=2
module a3(input clk, input [2:0] i, input [3:0] d, output logic [11:0] v);
 always_ff @(posedge clk) if (i < 7) v[0*6 + i] <= d[0];
 always_ff @(posedge clk) if (i < 6) v[1*6 + i] <= d[1];
endmodule
