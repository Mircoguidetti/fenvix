module m10(input clk, input c, input [7:0] a, b, output logic [7:0] y); always_ff @(posedge clk) y <= (c ? a : a) / a; endmodule
