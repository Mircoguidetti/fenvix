//C clk=2
module a6(input clk, input [3:0] i, input [3:0] d, input [3:0] a, output logic [7:0] q);
 logic [7:0] m [6];
 always_ff @(posedge clk) if (i < 6) m[i][3:0] <= d;
 always_ff @(posedge clk) if (i < 6) m[i][7:4] <= ~d;
 assign q = a < 6 ? m[a] : 0;
endmodule
