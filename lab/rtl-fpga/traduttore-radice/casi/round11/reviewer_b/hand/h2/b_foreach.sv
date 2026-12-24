//C clk=2
module b_foreach(input clk, input [7:0] d [0:3], output logic [9:0] sum, output logic [7:0] mx, output logic [1:0] ix);
 always_comb begin sum = 0; mx = 0; ix = 0; foreach (d[k]) begin sum += d[k]; if (d[k] > mx) begin mx = d[k]; ix = k[1:0]; end end end endmodule
