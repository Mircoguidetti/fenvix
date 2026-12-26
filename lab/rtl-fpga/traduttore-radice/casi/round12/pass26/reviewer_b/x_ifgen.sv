//C clk=2,ck2=6@1 rst_n
interface sif (input logic c, input logic rn); logic v, r; logic [7:0] d; logic gc; logic l; always_latch if (!c) l = v; assign gc = c & l; modport m(output v, d, input r, gc, c, rn); modport s(input v, d, gc, c, rn, output r); endinterface
module src(sif.m i, input [7:0] a, input e); always_ff @(posedge i.c or negedge i.rn) if (!i.rn) begin i.v <= 0; i.d <= 0; end else if (!i.v || i.r) begin i.v <= e; i.d <= a; end endmodule
module snk(sif.s i, output logic [7:0] q, input s); always_ff @(posedge i.gc or negedge i.rn) if (!i.rn) q <= 0; else if (i.r) q <= q + i.d; assign i.r = s & i.v; endmodule
module ifgen(input clk, ck2, rst_n, input [7:0] a, input e, s, output [1:0][7:0] q); sif i [2] (.c(clk), .rn(rst_n)); sif k(ck2, rst_n);
 src s0(i[0], a, e); snk n0(i[0], q[0], s); src s1(k, ~a, s); snk n1(k, q[1], e); assign i[1].v = 0; endmodule
