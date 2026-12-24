module m4(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z, output logic o);
  logic [7:0] t; logic [6000:0] c, d, e;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = t ^ x; endfunction
  always_comb begin y = f(8'h1, 2); t = a; z = t; end
  always_comb begin e = c ^ {6000+1{a[1]}}; c = {d[6000-1:0], a[0]}; end
  always_comb d = e;
  assign o = d[6000];
endmodule
