module f2 (input clk, input [3:0] a, output logic [3:0] z);
  function automatic [3:0] f(input [3:0] v); int k; f = 0; k = 0; for (int i = 0; i < 4; i++) begin if (k++ < 2) f[k] = v[i]; else f[k] = ~v[i]; end endfunction
  always_ff @(posedge clk) z <= f(a);
endmodule
