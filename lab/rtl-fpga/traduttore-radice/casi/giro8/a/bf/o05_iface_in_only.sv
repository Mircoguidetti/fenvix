interface b_if; logic [3:0] d; logic v; modport s(input d, v); endinterface
module cs(input clk, b_if.s p, output reg [3:0] q); always_ff @(posedge clk) if (p.v) q <= p.d; endmodule
module o05_iface_in_only(input clk, input [3:0] a, output [3:0] q); b_if i(); assign i.d = a + 1; assign i.v = a[0]; cs v(clk, i, q); endmodule
