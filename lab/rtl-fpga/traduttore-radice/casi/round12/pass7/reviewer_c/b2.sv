module b2(input clk, input [7:0] a, output logic [7:0] y);
  logic [7:0] g; logic [7:0] m[2];
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else begin g = g + 1; f = x ^ g; end endfunction
  always_comb begin g = a; m = '{g + f(a, 1), f(a, 1) - g}; y = m[0] ^ {m[1][3:0], m[1][7:4]}; end
endmodule
