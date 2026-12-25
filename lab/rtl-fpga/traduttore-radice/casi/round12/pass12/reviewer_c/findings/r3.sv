module r3(input clk, input [2:0] a, output logic [1:0] y);
  assign y[0] = a[0];
  always_comb begin automatic logic u; if (a[1]) u = y[0]; y[1] = a[1] & u; end
endmodule
