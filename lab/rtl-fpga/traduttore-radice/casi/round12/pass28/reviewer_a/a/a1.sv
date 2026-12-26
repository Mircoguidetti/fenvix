//C clk=2
module a1(input clk, input [2:0] i, input [3:0] d, output logic [5:0] v, output logic [5:0] w);
 always_ff @(posedge clk) if (i < 7) v[i] <= d[0];
 always_ff @(posedge clk) if (i < 6) w[i] <= d[0];
endmodule
