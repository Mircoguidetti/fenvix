// interface with functions, modport, arrays of interfaces, generate if on params, bind
interface bus_if #(parameter W=8)(input logic clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r, clk, import fire); modport s(input d, v, clk, output r, import fire); function automatic logic fire(); return v & r; endfunction endinterface
module stage #(parameter K=1)(bus_if.s i, bus_if.m o, input logic rst); logic f; logic [7:0] q; assign i.r = ~f | o.r, o.v = f; if (K==1) assign o.d = q + 8'd1; else if (K==2) assign o.d = {q[3:0],q[7:4]}; else assign o.d = ~q;
  always_ff @(posedge i.clk) if (rst) f <= 0; else begin if (i.fire()) begin q <= i.d; f <= 1; end else if (o.fire()) f <= 0; end endmodule
module mon(input logic clk, input logic f, output logic [3:0] c); always_ff @(posedge clk) c <= f ? c+1 : c; endmodule
module t(input logic clk, rst, input logic [7:0] d, input logic v, output logic r, output logic [7:0] q, output logic qv, input logic qr, output logic [3:0] n);
  bus_if #(8) b[4](.clk(clk)); assign b[0].d = d, b[0].v = v, r = b[0].r, q = b[3].d, qv = b[3].v, b[3].r = qr;
  for (genvar i=0;i<3;i++) begin : g stage #(.K(i+1)) s(.i(b[i]), .o(b[i+1]), .rst); end assign n = g[1].s.k.c;
  bind stage mon k(.clk(i.clk), .f(f));
endmodule
