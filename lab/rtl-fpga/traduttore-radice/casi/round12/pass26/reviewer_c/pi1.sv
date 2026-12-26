module pi1(input clk, input [7:0] a, output logic [31:0] y); localparam logic signed [1:0][7:0] V = 16'h8001; localparam int W = V[1:0]; assign y = W + a; endmodule
