module e7(input [1:0] i, j, input [3:0] a, b, input en, output logic [31:0] q, output logic [3:0] o);
  always_latch if (en) q[{1'b0,i,2'b0} +: 4] = a; 
  always_latch if (a[0]) q[{1'b1,j,2'b0} +: 4] = b;
  assign o = q[{b[0],i,2'b0} +: 4];
endmodule
