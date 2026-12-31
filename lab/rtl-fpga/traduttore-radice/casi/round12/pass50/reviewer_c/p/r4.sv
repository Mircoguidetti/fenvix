module r4 (input logic [15:0] w, output logic [7:0] up, dn);
  function automatic logic [7:0] f(input logic [3:0] w); int n; f = '0; n = 0; for (int l = 0; l < 4; l++) begin f[n] = ~w[l]; n = 2 * n + 1 + 0; end endfunction
  always_comb begin int n; n = 7; dn = '0; dn[n] = w[9]; up = f(w[3:0]); end
endmodule
