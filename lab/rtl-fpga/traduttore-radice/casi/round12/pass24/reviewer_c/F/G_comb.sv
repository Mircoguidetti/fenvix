module top(input [2:0] n, output logic [12:0] y, e, output logic [14:0] z, g);
  struct packed { logic [7:0] w; logic [4:0] v; } s;
  always_comb begin s = '0; s.v[n] = 1'b1; y = s; end
  always_comb begin e = '0; if (n < 5) e[n] = 1'b1; end
  always_comb begin z = '0; end
  assign g = 0;
endmodule
