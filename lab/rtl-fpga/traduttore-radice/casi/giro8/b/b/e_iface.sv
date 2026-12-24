interface bus_e_iface(input clk); logic v; logic [7:0] x; modport m(output v, x); modport s(input v, x); endinterface
module mm_e_iface(bus_e_iface.m o, input clk, input [7:0] d, input a); always_ff @(posedge o.clk) begin o.v <= a; o.x <= d; end endmodule
module ss_e_iface(bus_e_iface.s i, input clk, output reg [7:0] y); always_ff @(posedge clk) if (i.v) y <= i.x; endmodule
module e_iface(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); bus_e_iface k(clk); mm_e_iface mm(k, clk, d, a); wire [7:0] y; ss_e_iface ss(k.s, clk, y); always_ff @(posedge clk) begin q <= y; p <= k.x; end endmodule
