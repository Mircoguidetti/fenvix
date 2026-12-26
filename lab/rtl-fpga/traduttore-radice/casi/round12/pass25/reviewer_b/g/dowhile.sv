module top(input [3:0] i, output logic [15:0] y);
  always_comb begin y = 0; do y++; while (y < i); end
endmodule
