module t(input clk, input signed [31:0] d, k, output logic signed [31:0] o, p, q);
 wire average = 1'b0; wire signed [31:0] s = d + k;
 always_ff @(posedge clk) o <= average ? s / k : s;
 always_ff @(posedge clk) if (average) p <= s / k; else p <= s;
 wire signed [31:0] e = s / k; assign q = average ? e : s;
endmodule
