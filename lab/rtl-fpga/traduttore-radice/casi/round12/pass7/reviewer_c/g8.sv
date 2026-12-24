module g8(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] inc(input [7:0] x); g = g + 1; inc = x; endfunction
  always_comb begin g = a; m = '{inc(b), 8'd3}; m = '{inc(b), 8'd4};  y = m[0] ^ g; z = m[1]; end
endmodule
