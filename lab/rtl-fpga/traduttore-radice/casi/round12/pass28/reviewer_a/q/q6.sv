//C clk=2
module q6(input clk, input en, e2, input [2:0] i, j, input [7:0] a, b, output logic [7:0] o, p);
 logic [7:0] m [2][4]; always_comb begin for (int k = 0; k < 4; k++) m[0][k] = a + k; if (i < 4 && en) m[0][i] = b; end always_ff @(posedge clk) if (e2 && j < 4) m[1][j] <= b; assign o = m[0][i[1:0]], p = m[1][j[1:0]];
endmodule
