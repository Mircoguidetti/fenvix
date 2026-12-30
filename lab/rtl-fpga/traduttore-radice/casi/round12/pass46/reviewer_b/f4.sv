module f4 (input clk, input [3:0] a, output logic [3:0] z);
  function automatic [3:0] f(input [3:0] v); logic [3:0] s; int k; s = 0; k = 0; for (int i = 0; i < 4; i++) begin if (k++ < 2) s[k] = v[i]; else s[k] = ~v[i]; end return s; endfunction
  always_ff @(posedge clk) z <= f(a);
endmodule
