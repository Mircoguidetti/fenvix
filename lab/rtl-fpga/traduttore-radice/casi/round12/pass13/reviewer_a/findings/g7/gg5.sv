module gg5(input clk, input signed [70:0] a, input signed [8:0] b, input [6:0] s, output logic signed [80:0] y, output logic [140:0] z, output logic l, output logic [70:0] d, e);
 always_ff @(posedge clk) begin y <= (a >>> s) + b; z <= a * b; l <= a < b; d <= a / (b | 1); e <= a % (b | 1); end endmodule
