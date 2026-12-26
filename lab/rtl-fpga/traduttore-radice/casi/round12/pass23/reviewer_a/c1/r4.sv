//# r4
module t(input clk, input [7:0] d, output logic [31:0] o); localparam integer Q = $rtoi(-2.7), R = $ceil(2.1), S = $floor(-2.5), T = -2.5, U = $ln(1000)/$ln(2), V = $pow(2, 5) ; assign o = {Q[7:0]+U[7:0], R[7:0]+V[7:0], S[7:0], T[7:0]} ^ d; endmodule
