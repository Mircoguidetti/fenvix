module rf_array_pattern(input clk, input [7:0] a, output logic [7:0] q, r);
  logic [7:0] m [0:4]; logic [3:0][7:0] p;
  always_comb begin m = '{0: a, 2: 8'h5, 4: a + 1, default: 8'h77}; p = '{3: a, default: 8'h3}; end
  assign q = m[1] ^ m[4]; assign r = p[3] ^ p[0] ^ m[2] ^ m[0];
endmodule
