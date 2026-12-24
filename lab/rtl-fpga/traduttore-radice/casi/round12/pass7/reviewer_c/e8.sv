module e8(input [1:0] i, j, input [3:0] a, b, input en, output logic [31:0] q, output logic [3:0] o);
  always_comb begin q[7:0] = {a,b}; if (en) q[{3'b0,i[0],1'b0} +: 2] = 2'b10; q[7:4] = q[3:0] ^ a; end
  always_comb begin q[31:8] = '1; for (int k = 2; k < 8; k++) if (k[1:0] == j) q[k*4 +: 4] = b; end
  assign o = q[{b[0],i,2'b0} +: 4];
endmodule
