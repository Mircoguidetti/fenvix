module line2 #(parameter N=16,W=4096)(input clk, input ce, input [W-1:0] d, output [W-1:0] q);
 logic [W-1:0] l [0:N]; always_ff @(posedge clk) if (ce) begin l[0]<=d; for (int i=0;i<N;i++) l[i+1]<=l[i]; end assign q=l[N];
endmodule
