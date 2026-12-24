module e6(input [1:0] i, j, input [3:0] a, b, input en, output logic [31:0] q, output logic [3:0] o);
  always_comb begin q[15:0] = '1; if (en) q[{1'b0,i,2'b0} +: 4] = a; end
  always_comb begin q[31:16] = '0; q[{1'b1,j,2'b0} +: 4] = b; o = q[{1'b1,i,2'b0} +: 4]; end
endmodule
