module a4(input clk, input [3:0] a, b, output logic [7:0] y, output logic [3:0] z, output logic [3:0] c);
  integer i;
  always_comb begin y = 0; for (i=0;i<4;i=i+1) if (a[i]) y[i] = b[i]; end
  always_comb begin z = 0; if (a[0]) begin for (i=0;i<4;i=i+1) z[i] = b[3-i]; end end
  always @(i) c = i[3:0] + a;
endmodule
