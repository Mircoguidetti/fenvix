module e1(input clk, input [3:0] a, output logic [3:0] y [2]);
  always_ff @(posedge clk) for (int i = 0; i < 2; i++) y[i] <= {a[3:2], a[1:0]} / (a ^ 4'(i));
endmodule
