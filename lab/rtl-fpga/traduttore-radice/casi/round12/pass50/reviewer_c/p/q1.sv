module q1 (input logic [7:0] v, w, output logic y, z);
  function automatic logic f(input logic [7:0] x, input int j); return x[j]; endfunction
  always_comb begin int i; i = 1; z = w[i]; y = f(v, 9); end
endmodule
