//C clk=2
module c14(input clk, input rst, input [9:0] i, input we, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [300]; always_ff @(posedge clk) if (rst) m <= '{default: 8'h07}; else begin if (we && i < 300) m[i] <= d; q <= i < 300 ? m[i] : 0; end
endmodule
