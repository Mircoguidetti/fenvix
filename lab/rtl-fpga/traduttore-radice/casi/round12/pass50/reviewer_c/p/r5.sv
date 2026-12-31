module r5 (input logic [15:0] w, output logic [7:0] up, dn);
  function automatic logic [7:0] f(input logic [3:0] w); int n; f = '0; n = 0; for (int l = 0; l < 5; l++) begin f[n] = ~w[l & 3]; n = 2 * n + 1; end endfunction
  always_comb begin up = f(w[3:0]); dn = f(w[7:4]); end
endmodule
