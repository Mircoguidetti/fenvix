interface h #(int W=4); logic v, r; logic [W-1:0] d; modport o(output v, d, input r); modport i(input v, d, output r); endinterface
module st #(int K=1)(input logic clk, rst, h.i a, h.o b); logic f; logic [3:0] q; assign a.r = !f | b.r; assign b.v = f; assign b.d = q; always_ff @(posedge clk) if (rst) f <= 0; else if (a.r) begin f <= a.v; if (a.v) q <= a.d + K; end endmodule
module t(input logic clk, rst, iv, ordy, input logic [3:0] id, output logic irdy, ov, output logic [3:0] od);
 h c[0:3](); assign c[0].v = iv, c[0].d = id, irdy = c[0].r; for (genvar g=0; g<3; g++) begin : s st #(g+1) u(.clk,.rst,.a(c[g]),.b(c[g+1])); end assign ov = c[3].v, od = c[3].d, c[3].r = ordy;
endmodule
