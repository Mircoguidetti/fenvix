// top=t
module fa(input a,b,c, output s,o); assign s=a^b^c; assign o=(a&b)|(a&c)|(b&c); endmodule
module csarow #(W=64)(input [W-1:0] a,b,c, output [W-1:0] s,o); wire [W:0] k; assign k[0]=0; for (genvar i=0;i<W;i++) fa f(a[i],b[i],c[i],s[i],k[i+1]); assign o=k[W-1:0]; endmodule
module t #(N=16)(input clk, input [N-1:0] a,b, output logic [2*N-1:0] q); wire [2*N-1:0] s[N], c[N]; assign s[0]=b[0]?a:0; assign c[0]=0; for (genvar i=1;i<N;i++) csarow r(s[i-1],c[i-1],{{N{1'b0}},a&{N{b[i]}}}<<i,s[i],c[i]); always_ff @(posedge clk) q<=s[N-1]+c[N-1]; endmodule
