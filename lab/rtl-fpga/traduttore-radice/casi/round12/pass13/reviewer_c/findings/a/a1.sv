module a1(input clk, input [3:0] a, b, input cin, output [4:0] c, output logic [3:0] s);
  assign c[0] = 1'b0;
  genvar i;
  generate for (i=0;i<4;i=i+1) begin : g assign c[i+1] = a[i]&b[i] | c[i]&(a[i]^b[i]); assign s[i]=a[i]^b[i]^c[i]; end endgenerate
endmodule
