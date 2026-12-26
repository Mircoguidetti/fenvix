module t_real(input clk, input [7:0] a, output [31:0] o);
 parameter real F = 2.5; localparam int N = F; localparam int K = int'(-2.5); localparam int Z = $rtoi(2.9); localparam integer Y = 7/2.0; localparam int C = $ceil(8.0/3);
 assign o = {N[7:0], K[7:0], Z[3:0], Y[3:0], C[7:0]} ^ a; endmodule
