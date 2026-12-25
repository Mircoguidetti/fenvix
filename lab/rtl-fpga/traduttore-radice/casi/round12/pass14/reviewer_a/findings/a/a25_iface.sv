interface bif(input clk); logic v,r; logic [7:0] d; modport m(output v,d, input r, clk); modport s(input v,d,clk, output r); endinterface
module pm(bif.m b, input [7:0] x); always_ff @(posedge b.clk) if (!b.v || b.r) begin b.v <= x[0]; b.d <= x; end endmodule
module ps(bif.s b, output logic [7:0] o); logic f; assign b.r = !f; always_ff @(posedge b.clk) begin f <= b.v & b.r; if (b.v & b.r) o <= b.d; end endmodule
module t(input clk, input [7:0] x, output [7:0] o); bif b(clk); pm p(b,x); ps s(b,o); endmodule
