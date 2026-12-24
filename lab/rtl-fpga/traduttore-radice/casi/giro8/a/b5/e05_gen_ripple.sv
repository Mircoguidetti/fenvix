module fa(input a, b, ci, output s, co); assign {co, s} = a + b + ci; endmodule
module e05_gen_ripple(input clk, input [3:0] a, input [3:0] b, output reg [4:0] q); wire [4:0] c; wire [3:0] s; assign c[0] = 1'b0; genvar i; generate for (i = 0; i < 4; i = i + 1) begin : g fa u(a[i], b[i], c[i], s[i], c[i+1]); end endgenerate always @(posedge clk) q <= {c[4], s};
endmodule
