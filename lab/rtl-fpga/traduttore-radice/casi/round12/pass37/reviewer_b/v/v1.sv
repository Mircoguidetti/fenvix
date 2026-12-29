// comb loops through vectors that are false loops, mixing latch & values; carry-save multiplier array via generate in 2-D packed
module v1 #(N=6)(input clk,input [N-1:0] a,b,output [2*N-1:0] p); wire [N:0][2*N-1:0] s,c; assign s[0]='0; assign c[0]='0;
 for(genvar i=0;i<N;i++) begin wire [2*N-1:0] pp={{N{1'b0}},a&{N{b[i]}}}<<i; assign s[i+1]=s[i]^c[i]^pp; assign c[i+1]={(s[i]&c[i])|(s[i]&pp)|(c[i]&pp)}<<1; end assign p=s[N]+c[N];
endmodule
