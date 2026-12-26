//# e
module t(input clk, input [7:0] a, output [7:0] o, output [8:0] q); wire [7:0] c, s; genvar i; assign s[0] = a[0]; generate for (i=1;i<8;i=i+1) begin: g wire x; assign x = s[i-1] & a[i]; assign s[i] = x ^ a[i]; if (i > 1) begin: h assign c[i] = g[i-1].x; end else begin: h2 assign c[i] = 0; end end endgenerate assign c[0] = 1; assign o = s; assign q = c + s; endmodule
