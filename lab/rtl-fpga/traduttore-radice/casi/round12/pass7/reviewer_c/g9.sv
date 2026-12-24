module g9(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  always_comb begin g = a; for (int i = 0; i < 2; i++) begin g = g + 1; m = '{b, i}; z = m[1]; end y = m[0] ^ g; end
endmodule
