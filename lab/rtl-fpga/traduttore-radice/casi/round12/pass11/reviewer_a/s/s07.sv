interface bus #(parameter W = 8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r, clk); modport s(input d, v, clk, output r, import par); function automatic logic par(); return ^d; endfunction endinterface
module s07p(bus.m b, input [7:0] a); always_ff @(posedge b.clk) if (b.r) begin b.d <= a; b.v <= a[0]; end endmodule
module s07c(bus.s b, output logic [7:0] q, output logic p); assign b.r = !b.v || q[1]; always_ff @(posedge b.clk) if (b.v) q <= b.d ^ q; assign p = b.par(); endmodule
module s07(input clk, input [7:0] a, output [7:0] q [2], output [1:0] p);
 bus #(8) b [2] (.clk(clk)); for (genvar i = 0; i < 2; i++) begin : g s07p x(.b(b[i]), .a(a + 8'(i))); s07c y(.b(b[i]), .q(q[i]), .p(p[i])); end
endmodule
