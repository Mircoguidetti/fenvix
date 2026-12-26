//C clk=2
module x7(input clk, input rst, input [7:0] a, input [9:0] i, output logic [7:0] q);
 logic [7:0] m [1024] = '{default: '0}; always_ff @(posedge clk) begin if (a[7]) m[i] <= a; q <= m[i]; end
endmodule
