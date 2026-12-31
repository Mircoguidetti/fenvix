module p2 (input logic [7:0] v, w, output logic y, z);
  function automatic logic f(input logic [7:0] x, input int i); return x[i]; endfunction
  always_comb begin z = 0; for (int i = 1; i < 2; i++) begin z = w[i]; end y = f(v, 9); end
endmodule
