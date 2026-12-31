module r2 (input logic [7:0] v, output logic [7:0] y, z);
  function automatic logic [7:0] f(input logic d, input int j); f = '0; f[j] = d; endfunction
  always_comb begin int n; n = 1; z = '0; z[n] = v[0]; y = f(v[1], 9); end
endmodule
