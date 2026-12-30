module a2 #(parameter N=4)(input clk, input [N-1:0] mask, input [N-1:0][7:0] din, output logic [N-1:0][7:0] dout);
 // sparse expand
 logic [N-1:0][7:0] c; int k;
 always_comb begin k = 0; for (int i=0;i<N;i++) begin c[i] = '0; if (mask[i]) begin c[i] = din[k]; k++; end end end
 always_ff @(posedge clk) dout<=c;
endmodule
