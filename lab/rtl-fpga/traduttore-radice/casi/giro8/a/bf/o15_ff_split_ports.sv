module c(input clk, input [3:0] d, output reg [3:0] q); always @(posedge clk) q <= d; endmodule
module o15_ff_split_ports(input clk, input [7:0] a, output [7:0] q); c u(clk, a[3:0], q[3:0]); c v(clk, a[7:4], q[7:4]); endmodule
