module p9 (input logic [7:0] v, w, output logic y, z);
  function automatic logic f(input logic [7:0] x, input int n); return x[n + 1]; endfunction
  function automatic logic h(input logic [7:0] x); int n; n = 1; for (int k = 0; k < 1; k++) n = n + 0; return x[n] ^ f(x, 8); endfunction
  assign y = h(v), z = h(w);
endmodule
