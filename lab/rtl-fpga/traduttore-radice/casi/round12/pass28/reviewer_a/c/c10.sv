//C clk=2
module c10(input clk, input [9:0] i, input we, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [300] = '{default: 8'h5a}; always_ff @(posedge clk) begin if (we && i < 300) m[i] <= d; q <= i < 300 ? m[i] : 0; end
endmodule
