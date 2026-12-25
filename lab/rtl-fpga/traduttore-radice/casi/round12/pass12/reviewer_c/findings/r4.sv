module r4(input clk, input [2:0] a, output logic [1:0] y);
  assign y[0] = a[0];
  always_comb begin : k logic u; if (a[1]) u = y[0]; y[1] = a[1] ? u : a[2]; end
endmodule
