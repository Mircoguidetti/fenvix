interface bf #(parameter W = 8)(input clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); function automatic logic hs(); return v & r; endfunction endinterface
module o8s(bf.s i, bf.m o); logic [7:0] st; logic f; assign i.r = !f | o.r; always_ff @(posedge i.clk) begin if (i.r) f <= i.v; if (i.v & i.r) st <= i.d; end assign o.v = f; assign o.d = st; endmodule
module o8(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
bf x(clk), y(clk), z(clk); assign x.v = b[0], x.d = a, z.r = b[1]; o8s u(x, y), w(y, z); assign q = z.d; assign r = {z.v, x.r}; assign s = z.hs();
endmodule
