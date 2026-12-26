//C clk=2
module c15(input clk, input [2:0] i, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [4]; always_ff @(posedge clk) begin m <= '{0: d, 2: d + 8'd1, default: m[i[1:0]]}; q <= m[i[1:0]]; end
endmodule
