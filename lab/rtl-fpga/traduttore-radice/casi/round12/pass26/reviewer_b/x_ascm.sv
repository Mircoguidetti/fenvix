//C clk=2
module ascm(input clk, input we, input [1:0] i, j, input [0:7] d, output [0:7] q, output [0:1] h, output logic [0:31] f); reg [0:7] m [-1:2][3:0]; always @(posedge clk) begin if (we) m[int'(i) - 1][j] <= d; else m[0][j][2:5] <= d[4:7]; f <= {m[-1][0], m[2][3], m[1][1][0:3], m[0][2][4 +: 4], 8'h5a}; end assign q = m[int'(j) - 1][i]; assign h = q[i +: 2]; endmodule
