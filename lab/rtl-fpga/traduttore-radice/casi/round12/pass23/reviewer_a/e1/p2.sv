//# p2
module c(input [3:0] a, input b, output [1:0] y); assign y = {^a, a[0]&b}; endmodule
module t(input clk, input [15:0] a, input [3:0] b, output [7:0] o, output [7:0] p, output [3:0] q); c u[3:0](.a(a), .b(b), .y(o)); c v[0:3](.a(a), .b(b), .y(p)); and g[3:0](q, a[3:0], b, a[4]); endmodule
