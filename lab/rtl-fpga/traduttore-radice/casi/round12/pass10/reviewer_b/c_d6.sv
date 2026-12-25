module d6(input clk, input [7:0] a, b, input signed [7:0] sa, sb, output logic [7:0] o[12]);
 always_ff @(posedge clk) begin o[0] <= sa / (sb|8'sd1); o[1] <= sa % (sb|8'sd1); o[2] <= a / b; o[3] <= a % b; o[4] <= (sa*sb)>>>4; o[5] <= sa >>> b; o[6] <= {sa} >>> 2; o[7] <= sa + b >>> 1; o[8] <= -sa / 8'sd3; o[9] <= a ** 2; o[10] <= 8'(16'(a)*b/255); o[11] <= (sa < 0) ? -(sa) : sa; end endmodule
