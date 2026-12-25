module rf_gates(input clk, input [3:0] a, b, output [3:0] q, output r, s, t, u);
  and g0[3:0](q, a, b); nor g1(r, a[0], a[1], b[0]); xnor g2(s, a[2], b[2], b[3]); not g3(t, a[3]); buf g4(u, b[1]);
endmodule
