module pp9(input clk, input [7:0] a, output logic [7:0] y); wire t = 1; logic [7:0] m [0:3]; logic [7:0] k; wire w = k[0]; always @(posedge t) k <= 9; always_comb y = w ? a : 3; endmodule
