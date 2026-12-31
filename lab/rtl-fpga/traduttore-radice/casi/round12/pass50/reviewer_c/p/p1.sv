// a constant index past the end in a function, beside a variable of the same name with the cut value
module p1 (input logic [7:0] v, w, output logic y, z);
  function automatic logic f(input logic [7:0] x, input int i); return x[i]; endfunction
  always_comb begin int i; i = 1; z = w[i]; y = f(v, 9); end
endmodule
