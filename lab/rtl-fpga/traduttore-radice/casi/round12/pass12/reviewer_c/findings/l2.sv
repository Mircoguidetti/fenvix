module l2(input clk, input a, b, input [3:0] d, output logic [3:0] y);
  function automatic logic [3:0] f(input logic s, input [3:0] v);
    logic [3:0] u; if (s) u = v; return s ? u : 4'd3;
  endfunction
  logic [3:0] w;
  always_comb w = f(a, {y[2:0], b});
  always_comb y = {w[2:0], d[0]} ^ {3'b0, a};
endmodule
