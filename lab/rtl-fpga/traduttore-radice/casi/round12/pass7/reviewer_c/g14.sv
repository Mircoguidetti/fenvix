module g14(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g; int n;
  always_comb begin n = a; m = '{8'(n++), 8'd3}; if (b[0]) m = '{8'(n++), 8'd9}; y = m[0]; z = 8'(n) ^ m[1]; end
endmodule
