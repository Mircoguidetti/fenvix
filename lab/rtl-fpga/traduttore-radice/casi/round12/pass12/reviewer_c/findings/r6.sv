module r6(input clk, input [2:0] a, output logic [1:0] y);
  always_latch if (a[1]) y[0] = a[0];
  assign y[1] = y[0] & a[2];
endmodule
