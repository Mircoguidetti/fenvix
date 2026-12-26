//C clk=2
module x5(input clk, input rst, input [7:0] a, input [9:0] i, output logic [7:0] q);
 logic [7:0] m [2][1024]; initial for (int k = 0; k < 2; k++) for (int j = 0; j < 1024; j++) m[k][j] = 0; always_ff @(posedge clk) begin if (a[7]) m[a[1]][i] <= a; q <= m[a[0]][i]; end
endmodule
