interface bus_if #(parameter W=8)(input logic clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module src(bus_if.m b, input [7:0] a, input go); always_ff @(posedge go) begin end assign b.v = go; assign b.d = a; endmodule
module snk(bus_if.s b, output logic [7:0] s); assign b.r = s[0] | ~s[3]; always_ff @(posedge b.clk) if (b.v && b.r) s <= s + b.d; endmodule
module t(input clk, input [7:0] a, input go, output [7:0] s, output r); bus_if #(8) i(clk); src x(i, a, go); snk y(i, s); assign r = i.r; endmodule
