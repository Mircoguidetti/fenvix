module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 localparam real F = 2.5; localparam int X = int'(F * 4.0); localparam int Y = $rtoi(F * 3.0); localparam int Z = $ceil(F); assign q = d + X, r = e + Y + Z;
endmodule
