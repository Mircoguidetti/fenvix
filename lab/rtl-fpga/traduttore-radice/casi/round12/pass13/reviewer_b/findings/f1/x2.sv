module x2(input clk, input [7:0] b, output logic [7:0] q); initial q <= 4; always @(posedge clk) q <= b; endmodule
