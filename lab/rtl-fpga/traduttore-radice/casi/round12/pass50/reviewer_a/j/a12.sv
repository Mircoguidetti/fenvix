module t #(parameter N=4)(input clk, rst, input [N-1:0][7:0] a, input push, output logic [7:0] mx, output logic [10:0] sum, output logic [$clog2(N):0] cnt);
 logic [7:0] tr [2*N-1]; logic [10:0] sm [2*N-1];
 for (genvar i=0;i<N;i++) begin assign tr[N-1+i]=a[i]; assign sm[N-1+i]=11'(a[i]); end
 for (genvar i=0;i<N-1;i++) begin assign tr[i] = tr[2*i+1]>tr[2*i+2] ? tr[2*i+1] : tr[2*i+2]; assign sm[i]=sm[2*i+1]+sm[2*i+2]; end
 always_ff @(posedge clk) begin mx<=tr[0]; sum<=sm[0]; if (rst) cnt<=0; else if (push && cnt<N) cnt<=cnt+1; end
endmodule
