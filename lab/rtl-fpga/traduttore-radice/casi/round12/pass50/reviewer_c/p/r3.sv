module r3 (input logic [7:0] v, output logic [7:0] y, z);
  function automatic logic [7:0] f(input logic d, input int j); int n; f = '0; n = j; f[n] = d; endfunction
  always_comb begin y = f(v[1], 9); z = f(v[0], 1); end
endmodule
