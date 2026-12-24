module h1(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] f(input [7:0] x); g = g + 1; f = x ^ 8'h55; endfunction
  always_comb begin g = a; m = '{g + f(a), {g[3:0], 4'd0} ^ f(b) ^ g}; y = m[0]; z = m[1] ^ g; end
endmodule
