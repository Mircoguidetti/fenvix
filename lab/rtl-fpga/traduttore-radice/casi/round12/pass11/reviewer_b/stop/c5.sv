// top=t
module cell_(input clk, rst_n, input in, output logic out); always_ff @(posedge clk or negedge rst_n) if (!rst_n) out<=0; else out<=in; endmodule
module t #(N=8)(input clk, rst_n, d, input [N-1:0] load, input sh, output [N-1:0] q, output logic [N:0] p, output logic [3:0][7:0] pipe, input [7:0] x); // shift reg as wires p[0]=d
 assign p[0]=d; for (genvar i=0;i<N;i++) begin cell_ c(clk,rst_n,sh?p[i]:load[i],p[i+1]); end assign q=p[N:1];
 assign pipe[0]=x; for (genvar i=1;i<4;i++) always_ff @(posedge clk) pipe[i]<=pipe[i-1]; endmodule
