interface bus; logic [7:0] d; logic v; modport m(output d, v); modport s(input d, v); endinterface
module st(input clk, bus.s i, bus.m o); always_ff @(posedge clk) begin o.v <= i.v; if (i.v) o.d <= i.d + 1; end endmodule
module multi(input clk, input [7:0] d, input v, output [7:0] q, output w); bus b[3](); assign b[0].d = d, b[0].v = v; st s0(clk, b[0], b[1]); st s1(clk, b[1], b[2]); assign q = b[2].d, w = b[2].v; endmodule
