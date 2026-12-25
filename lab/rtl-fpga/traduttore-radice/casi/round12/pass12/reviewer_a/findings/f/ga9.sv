module ga9(input clk, input [7:0] d, input v, output logic [7:0] q, output logic r);
 ch #(8) c0(), c1(); prod p(clk, d, v, c0); mid m(clk, c0, c1); always_ff @(posedge clk) if (c1.v) q <= c1.d; assign c1.r = q[0] | ~v; assign r = c0.r;
endmodule
interface ch #(parameter W = 4); logic [W-1:0] d; logic v, r; modport s(output d, v, input r); modport k(input d, v, output r); function logic fire(); return v & r; endfunction endinterface
module prod(input clk, input [7:0] d, input v, ch.s o); always_ff @(posedge clk) begin if (o.r) begin o.d <= d; o.v <= v; end end endmodule
module mid(input clk, ch.k i, ch.s o); logic [7:0] b; logic f; assign i.r = !f | o.r; assign o.v = f; assign o.d = b; always_ff @(posedge clk) if (i.fire()) begin b <= i.d + 1; f <= 1; end else if (o.r) f <= 0; endmodule
