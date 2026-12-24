interface b_if(input clk); logic [3:0] d; logic v; modport m(output d, v); modport s(input d, v); endinterface
module pr(input clk, input [3:0] a, b_if.m p); assign p.d = a + 1; assign p.v = a[0]; endmodule
module cs(input clk, b_if.s p, output reg [3:0] q); always_ff @(posedge clk) if (p.v) q <= p.d; endmodule
module i15_iface(input clk, input [3:0] a, output [3:0] q); b_if i(clk); pr u(clk, a, i); cs v(clk, i, q); endmodule
