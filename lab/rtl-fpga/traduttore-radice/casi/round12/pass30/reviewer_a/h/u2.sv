interface bus #(parameter W = 8)(input logic clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r, clk); modport s(input d, v, clk, output r); function automatic logic fire(); return v & r; endfunction endinterface
module src #(parameter K = 1)(bus.m b, input [7:0] i); always_ff @(posedge b.clk) if (!b.v || b.r) begin b.d <= i + K; b.v <= i[0]; end endmodule
module snk(bus.s b, output logic [7:0] q); logic [1:0] c; assign b.r = c != 3; always_ff @(posedge b.clk) begin c <= c + 1; if (b.fire()) q <= q ^ b.d; end endmodule
module u2(input clk, input [7:0] i, output [7:0] q [3]); bus #(8) b[3](clk); for (genvar g = 0; g < 3; g++) begin src #(g + 1) a(b[g], i ^ 8'(g)); snk k(b[g], q[g]); end endmodule
