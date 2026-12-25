module m13(input clk, input c, input [7:0] a, b, output logic [7:0] y); wire on = 1; always_ff @(posedge clk) y <= (on ? a : b) / a; endmodule
