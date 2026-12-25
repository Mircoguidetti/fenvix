module t(input clk, input signed [31:0] a, b, c, output logic signed [31:0] o, p, q, r);
 wire signed [31:0] s = a + b;
 always_ff @(posedge clk) o <= s / 3;
 always_ff @(posedge clk) p <= s / c;
 always_ff @(posedge clk) q <= (s / c) + 1;
 assign r = s / 3;
endmodule
