module x5(input clk, input [7:0] b, input [2:0] i, output logic [7:0] q); initial q <= 4; always @(posedge clk) q[i] <= b[i]; endmodule
