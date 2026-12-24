module g4(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] g;
  function automatic logic hit(input [7:0] x); g = g + 1; hit = x[0] ^ g[1]; endfunction
  always_comb begin g = a; y = 0; while (g < 8'd200 && hit(b)) begin y = y + 1; if (y > 5) break; end z = g; end
endmodule
