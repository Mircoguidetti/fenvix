//C clk=2
module a7(input clk, input [3:0] i, input [3:0] d, input [3:0] a, output logic [7:0] q);
 logic [7:0] m [8];
 always_ff @(posedge clk) if (i < 4) m[i] <= {d, d};
 always_ff @(posedge clk) if (i >= 4 && i < 9) m[i] <= {d, ~d};
 assign q = a < 8 ? m[a] : 0;
endmodule
