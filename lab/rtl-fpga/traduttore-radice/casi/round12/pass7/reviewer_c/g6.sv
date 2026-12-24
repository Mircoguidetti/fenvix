module g6(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] g;
  function automatic logic [7:0] hit(input [7:0] x); g = g + 1; hit = x ^ g; endfunction
  always_comb begin g = a; y = {hit(b)} ^ {<<4{hit(g)}} ^ hit(hit(b)); if (a[0] || hit(b) > 7) z = g; else z = 1; end
endmodule
