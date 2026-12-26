//C clk=2
module a9(input clk, input [15:0] i, input [15:0] j, input [3:0] d, output logic [7:0] v, output logic [7:0] w);
 always_ff @(posedge clk) if (i < 8) v[i] <= d[0];
 always_ff @(posedge clk) if (i < 9 && j == 3) w[i] <= d[0];
endmodule
