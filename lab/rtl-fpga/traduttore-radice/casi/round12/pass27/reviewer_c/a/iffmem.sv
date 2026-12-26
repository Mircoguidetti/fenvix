module top(input clk, input [1:0] i, input w, input [3:0] a, output logic [3:0] q);
 logic en [4]; initial for (int k=0;k<4;k++) en[k]=k[0];
 always_ff @(posedge clk) if (w) en[i] <= a[0];
 always_ff @(posedge clk iff en[i]) q <= q + a;
endmodule
