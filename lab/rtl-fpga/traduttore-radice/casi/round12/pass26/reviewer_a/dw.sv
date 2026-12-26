module dw(input clk, input [3:0] i, output logic [15:0] y);
  always_comb begin automatic int k = 0; do begin k++; end while (k < i); y = k; end
endmodule
