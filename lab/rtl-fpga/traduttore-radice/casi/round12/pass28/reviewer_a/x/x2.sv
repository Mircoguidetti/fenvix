//C clk=2
module x2(input clk, input rst, input [7:0] a, input [8:0] i, output logic [7:0] q);
 logic [7:0] m [2][300]; always_ff @(posedge clk) if (rst) m <= '{default: '0}; else begin if (a[7] && i < 300) m[a[1]][i] <= a; q <= i < 300 ? m[a[0]][i] : 0; end
endmodule
