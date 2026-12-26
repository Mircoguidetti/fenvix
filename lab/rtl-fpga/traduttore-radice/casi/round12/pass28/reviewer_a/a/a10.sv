//C clk=2
module a10(input clk, input signed [15:0] i, input [3:0] d, output logic [7:0] v, output logic [7:0] w);
 always_ff @(posedge clk) if (i < 8) v[i] <= d[0];
 always_ff @(posedge clk) if (!(i > 7) && !(i < 0)) w[i] <= d[0];
endmodule
