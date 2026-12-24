interface b_if #(parameter W = 4); logic [W-1:0] d; modport s(input d); endinterface
module cs(input clk, b_if.s p, output reg [7:0] q); always_ff @(posedge clk) q <= p.d + 1; endmodule
module o08_iface_param(input clk, input [7:0] a, output [7:0] q, r); b_if #(6) i(); b_if j(); assign i.d = a; assign j.d = a; cs v(clk, i, q); cs w(clk, j, r); endmodule
