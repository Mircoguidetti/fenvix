module t(input clk, input [7:0] a, output reg [7:0] y); string s; always_comb s = a[0]?"ab":"cd"; always @(posedge clk) y<=s[0]; endmodule
