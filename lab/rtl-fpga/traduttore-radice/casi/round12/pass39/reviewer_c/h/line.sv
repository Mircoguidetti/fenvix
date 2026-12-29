module line #(parameter N=16,W=4096)(input clk, input ce, input [W-1:0] d, output [W-1:0] q);
 logic [W-1:0] l [0:N]; assign l[0]=d; for (genvar i=0;i<N;i++) always_ff @(posedge clk) if (ce) l[i+1]<=l[i]; assign q=l[N];
endmodule
