//C clk=2
module a4(input clk, input signed [3:0] i, input [3:0] d, output logic [7:0] v, output logic [3:0] w);
 always_ff @(posedge clk) if (i < 4) v[i + 4] <= d[0];
 always_ff @(posedge clk) if (i > -1) w[i] <= d[0];
endmodule
