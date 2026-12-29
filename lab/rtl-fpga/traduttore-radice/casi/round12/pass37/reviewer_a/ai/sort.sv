module sort #(parameter N=8,W=8)(input logic clk, input logic [N-1:0][W-1:0] a, output logic [N-1:0][W-1:0] q);
 function automatic logic [N-1:0][W-1:0] srt(input logic [N-1:0][W-1:0] x); logic [W-1:0] t; for (int i=0;i<N;i++) for (int j=i%2;j<N-1;j+=2) if (x[j]>x[j+1]) begin t=x[j]; x[j]=x[j+1]; x[j+1]=t; end return x; endfunction
 always_ff @(posedge clk) q<=srt(a);
endmodule
