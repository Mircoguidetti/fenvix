module line3 #(parameter N=16,W=4096)(input clk, input ce, input [W-1:0] d, output [W-1:0] q);
 wire [W-1:0] l [0:N]; assign l[0]=d; for (genvar i=0;i<N;i++) begin logic [W-1:0] r; always_ff @(posedge clk) if (ce) r<=l[i]; assign l[i+1]=r; end assign q=l[N];
endmodule
