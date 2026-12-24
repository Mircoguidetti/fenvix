module b3(input clk, input [7:0] a, output logic [7:0] y);
  logic [7:0] g;
  function automatic [7:0] f(input [7:0] x); g = g + 1; f = x ^ g; endfunction
  always_comb begin g = a; y = g + f(a); end
endmodule
