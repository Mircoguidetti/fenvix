// tristate-free bus mux with unpacked array ports, multi-driver of slices, assign chains
module sub(input clk,input [7:0] i[4],input [1:0] s,output logic [7:0] o,output [7:0] p[2]); always_ff @(posedge clk) o<=i[s]; assign p[0]=i[s]^o, p[1]=i[~s]; endmodule
module e3(input clk,input [15:0][7:0] d,input [3:0][1:0] s,output [7:0] o,output [3:0][7:0] x,output logic [7:0] pp[4][2]);
 logic [7:0] lv[4][4],l2[4]; for(genvar i=0;i<16;i++) assign lv[i/4][i%4]=d[i]; for(genvar i=0;i<4;i++) begin sub u(clk,lv[i],s[i],l2[i],pp[i]); assign x[i]=l2[i]; end logic [7:0] nc[2]; sub f(clk,l2,s[0]^s[1],o,nc);
endmodule
