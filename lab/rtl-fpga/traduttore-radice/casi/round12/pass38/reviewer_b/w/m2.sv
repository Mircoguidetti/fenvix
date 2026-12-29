module m2(input clk, input signed [31:0] a, b, input signed [71:0] c, output logic signed [71:0] q);
always_ff @(posedge clk) q <= c + a * b;
endmodule
