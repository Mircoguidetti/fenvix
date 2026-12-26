module sat1(input clk, input signed [7:0] a, b, output logic signed [7:0] q); wire signed [8:0] s = a + b; always_ff @(posedge clk) q <= s > 127 ? 8'sd127 : s < -128 ? -8'sd128 : s[7:0]; endmodule
