module sortnet #(parameter N=16, W=12)(input logic clk, input logic [W-1:0] a [N], output logic [W-1:0] y [N]);
  always_ff @(posedge clk) begin automatic logic [W-1:0] t [N] = a; automatic logic [W-1:0] x;
    for (int p=1;p<N;p*=2) for (int k=p;k>0;k/=2) for (int j=k%p;j+k<N;j+=2*k) for (int i=0;i<k;i++) if (i+j+k<N && (i+j)/(2*p) == (i+j+k)/(2*p)) if (t[i+j] > t[i+j+k]) begin x = t[i+j]; t[i+j] = t[i+j+k]; t[i+j+k] = x; end
    y <= t; end
endmodule
