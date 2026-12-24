module g2(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] inc(input [7:0] x); g = g + 1; inc = x; endfunction
  always_comb begin g = a; for (int i = 0; i < 2; i++) begin m = '{inc(b), i}; z = m[1]; end y = m[0] ^ g; end
endmodule
