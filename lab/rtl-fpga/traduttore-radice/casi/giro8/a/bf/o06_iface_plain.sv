interface b_if; logic [3:0] d; logic v; endinterface
module pr(input [3:0] a, b_if p); assign p.d = a + 1; assign p.v = a[0]; endmodule
module o06_iface_plain(input clk, input [3:0] a, output reg [3:0] q); b_if i(); pr u(a, i); always_ff @(posedge clk) if (i.v) q <= i.d; endmodule
