module a3(input clk, input [1:0] ra, wa, input we, input [3:0][7:0] d, output logic [3:0][7:0] q);
logic [7:0] m [4][4]; for (genvar b = 0; b < 4; b++) begin always_ff @(posedge clk) if (we) m[wa + 2'(b)][b] <= d[b]; assign q[b] = m[ra ^ 2'(b)][b]; end endmodule
