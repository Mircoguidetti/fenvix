module e3(input clk, input [3:0] a, output logic [7:0] y);
  always_comb begin y = 0;
    for (int i = 0; i < 2; i++) y[i*4 +: 4] = {a[3:2], a[1:0]} / (a ^ 4'(i));
  end
endmodule
