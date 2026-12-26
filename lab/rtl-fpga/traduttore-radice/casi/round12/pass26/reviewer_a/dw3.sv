module dw3(input clk, input [3:0] i, output logic [15:0] y);
  logic [15:0] k;
  always_comb begin k = 0; while (k < i) k = k + 1; y = k; end
endmodule
