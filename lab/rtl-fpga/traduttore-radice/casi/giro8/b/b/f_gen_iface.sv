interface bi_f_gen_iface; logic v; logic [7:0] x; modport m(output v, x); modport s(input v, x); endinterface
module mm_f_gen_iface(bi_f_gen_iface.m o, input clk, input [7:0] d, input a); assign o.v = a; assign o.x = d; endmodule
module ss_f_gen_iface(bi_f_gen_iface.s i, input clk, output reg [7:0] y); always_ff @(posedge clk) if (i.v) y <= i.x; endmodule
module f_gen_iface(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); bi_f_gen_iface k(); mm_f_gen_iface mm(k, clk, d, a); wire [7:0] y; ss_f_gen_iface ss(k, clk, y); always_ff @(posedge clk) begin q <= y; p <= k.x; end endmodule
