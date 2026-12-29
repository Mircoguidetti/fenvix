module pq(input logic [3:0] a, output logic [3:0] y);
 always_comb begin y=0; for (int l=0;l<4;l++) y[7-1-l] = a[l]; end
endmodule
