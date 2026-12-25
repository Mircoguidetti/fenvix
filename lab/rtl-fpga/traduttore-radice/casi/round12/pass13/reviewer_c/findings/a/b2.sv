module b2(input clk, input [3:0] a, b, output logic [7:0] y, output logic [3:0] z);
  integer i;
  always @* begin y = 0; if (a[1]) for (i=0;i<4;i=i+1) if (a[i]) y[i] = b[i]; end
  always @(posedge clk) begin if (a[0]) begin for (i=0;i<4;i=i+1) z[i] <= b[3-i]; end end
endmodule
