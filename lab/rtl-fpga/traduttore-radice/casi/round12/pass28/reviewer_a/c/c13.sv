//C clk=2
module c13(input clk, input [9:0] i, input we, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [299:0]; initial m = '{0: 8'h11, 7: 8'h22, 299: 8'h33, default: 8'h01}; always_ff @(posedge clk) begin if (we && i < 300) m[i] <= d; q <= i < 300 ? m[i] : 0; end
endmodule
