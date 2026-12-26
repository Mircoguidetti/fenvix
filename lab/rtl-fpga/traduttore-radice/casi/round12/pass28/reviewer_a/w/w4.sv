//C clk=2
module w4(input clk, input [7:0] a, input [8:0] i, output logic [7:0] q);
 logic [7:0] m [2][300]; initial m = '{'{default: 8'd1}, '{5: 8'd9, default: 8'd2}}; always_ff @(posedge clk) begin if (a[7] && i < 300) m[a[1]][i] <= a; q <= i < 300 ? m[a[0]][i] : 0; end
endmodule
