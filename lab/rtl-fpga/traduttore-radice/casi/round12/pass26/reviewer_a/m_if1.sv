interface bus #(parameter int W = 8)(input logic clk); logic [W-1:0] d; logic v; logic r; modport s(output d, v, input r, clk); modport t(input d, v, clk, output r); function automatic logic go(); return v & r; endfunction endinterface
module src(bus.s b, input [7:0] a); always_ff @(posedge b.clk) if (b.r) begin b.d <= a; b.v <= a[0]; end endmodule
module snk(bus.t b, output logic [7:0] q); assign b.r = ~q[7] | ~b.v; always_ff @(posedge b.clk) if (b.go()) q <= q + b.d; endmodule
module if1(input clk, input [7:0] a [2], output [7:0] q [2]); bus #(8) b [2] (clk); for (genvar g = 0; g < 2; g++) begin : l src u(b[g], a[g]); snk w(.b(b[g]), .q(q[g])); end endmodule
