//C clk=2
module l7(input clk, input [2:0] n, input [7:0] d, output logic [7:0] w);
 always_ff @(posedge clk) for (int i = 0; i < 8; i++) if (i < n) w[i] <= d[i]; else if (i + 2 < 8) w[i + 2] <= d[0];
endmodule
