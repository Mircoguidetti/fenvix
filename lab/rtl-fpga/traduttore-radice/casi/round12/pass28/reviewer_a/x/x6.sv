//C clk=2
module x6(input clk, input rst, input [7:0] a, input [9:0] i, output logic [7:0] q);
 logic [7:0] m [2][1024] = '{default: '0}; always_ff @(posedge clk) begin if (a[7]) m[a[1]][i] <= a; q <= m[a[0]][i]; end
endmodule
