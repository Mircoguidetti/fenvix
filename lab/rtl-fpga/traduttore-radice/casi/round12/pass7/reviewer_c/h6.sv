module h6(input clk, input [7:0] a, input en, b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t[4];
  function automatic [7:0] f(input [2:0] n); if (n == 0) f = t[0]; else f = f(n-1) ^ t[n[1:0]]; endfunction
  always_comb begin for (int i = 0; i < 4; i++) t[i] = a + 8'(i); y = f(3); z = en ? f(2) : t[b]; end
endmodule
