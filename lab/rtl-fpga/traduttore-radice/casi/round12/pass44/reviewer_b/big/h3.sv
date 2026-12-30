module h3 #(parameter N=1024)(input clk, input [N-1:0] a, b, input [$clog2(N)-1:0] s, output logic [N-1:0] y, z, output logic [$clog2(N):0] c, p, output logic [15:0] h);
 always_ff @(posedge clk) begin y<=a>>s; z<=(a<<s)|(b>>(N-s)); c<=$countones(a^b); p<='0; for (int i=0;i<N;i++) if (a[i]) p<=($clog2(N)+1)'(i); h<=16'(a%b[31:0] ); end
endmodule
