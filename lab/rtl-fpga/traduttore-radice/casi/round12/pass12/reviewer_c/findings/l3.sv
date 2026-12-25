module l3(input clk, input a, b, input [3:0] d, output logic [3:0] y, w);
  // bit loop, no real loop: y[k+1] from w[k], w[k] from y[k]
  function logic [3:0] f(input logic s, input [3:0] v);
    logic [3:0] u; if (s) u = v; return u ^ {4{s}};
  endfunction
  always_comb w = f(a, {y[2:0], b});
  always_comb y = {w[2:0], d[0]} ^ {3'b0, a};
endmodule
