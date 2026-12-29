module m1(input clk, input [63:0] a, b, output logic [127:0] q);
always_ff @(posedge clk) q <= a * b;
endmodule
