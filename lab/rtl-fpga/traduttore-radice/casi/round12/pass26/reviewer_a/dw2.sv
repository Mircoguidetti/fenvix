module dw2(input clk, input [3:0] i, output logic [15:0] y);
  logic [15:0] k;
  always_comb begin k = 0; do k = k + 1; while (k < i); y = k; end
endmodule
