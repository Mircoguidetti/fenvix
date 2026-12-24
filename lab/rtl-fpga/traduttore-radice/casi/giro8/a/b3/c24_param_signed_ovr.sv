module c #(parameter P = 4'd9)(input [7:0] a, output [15:0] y); assign y = a + P; endmodule
module c24_param_signed_ovr(input clk, input [7:0] a, output reg [15:0] q); wire [15:0] n, m; c #(-1) u(a, n); c #(4'sd9) v(a, m); always @(posedge clk) q <= n ^ (m << 1);
endmodule
