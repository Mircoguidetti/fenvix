
module x7(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [3:0][3:0][7:0] m; always_ff @(posedge clk) begin m[i] <= v; for (int k = 0; k < 4; k++) if (e) m[k][j] <= a; end assign q = m[j][i]; assign r = m[i];
endmodule
