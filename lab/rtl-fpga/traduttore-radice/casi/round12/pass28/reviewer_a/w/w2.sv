//C clk=2
module w2(input clk, input [7:0] a, input [8:0] i, output logic [7:0] q);
 logic [7:0] m [260]; always_ff @(posedge clk) begin if (a == 0) m <= '{260{8'h5a}}; else if (i < 260) m[i] <= a; q <= i < 260 ? m[i] : 0; end
endmodule
