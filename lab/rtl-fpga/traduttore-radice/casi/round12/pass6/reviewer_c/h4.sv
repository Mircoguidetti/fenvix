module h4(input clk, input [7:0] a, input [2:0] b, output logic [7:0] y, output logic [7:0] z);
  always_comb begin int i; i = b; z = 0;
    while (i++ < 6) z = z + a[i[2:0]];
    y = '0; for (int k = 0; k < 8 && !y[7]; ) y[k++] = a[k & 7];
  end
endmodule
