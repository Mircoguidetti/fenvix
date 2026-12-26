//C clk=2
module w3(input clk, input [7:0] a, input [8:0] i, output logic [7:0] q);
 logic signed [7:0] m [300] = '{default: -4'sd3}; always_ff @(posedge clk) q <= i < 300 ? m[i] + a : 0;
endmodule
