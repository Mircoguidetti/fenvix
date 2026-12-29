module fa(input logic a,b,c, output logic s,co); assign s=a^b^c; assign co=a&b|a&c|b&c; endmodule
module csa #(parameter W=32)(input logic [W-1:0] a,b,c, output logic [W-1:0] s,o); logic [W:0] t; assign t[0]=0; for (genvar i=0;i<W;i++) fa f(a[i],b[i],c[i],s[i],t[i+1]); assign o=t[W-1:0]; endmodule
module t4 #(parameter N=16)(input logic clk, input logic signed [N-1:0][15:0] x,y, output logic signed [31:0] z);
 logic [31:0] p[N], s[N], c[N]; for (genvar i=0;i<N;i++) assign p[i]=$signed(x[i])*$signed(y[i]); assign s[0]=p[0]; assign c[0]=0; for (genvar i=1;i<N;i++) csa u(s[i-1],c[i-1],p[i],s[i],c[i]); always_ff @(posedge clk) z<=s[N-1]+c[N-1];
endmodule
