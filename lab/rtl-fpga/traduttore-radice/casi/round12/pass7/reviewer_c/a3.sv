module a3(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t;
  always_comb begin y = (t ^ 8'h1) + 2; t = a; z = t; end
endmodule
