interface e6_if; logic [3:0] n, d, q; modport m(input n, d, output q); endinterface
module e6_div(e6_if.m b); always_comb b.q = b.n / b.d; endmodule
module e6(input clk, input [3:0] a, output logic [3:0] y);
  e6_if i(); assign i.n = {a[3:1], a[0]}, i.d = a; e6_div u(.b(i));
  always_ff @(posedge clk) y <= y + i.q;
endmodule
