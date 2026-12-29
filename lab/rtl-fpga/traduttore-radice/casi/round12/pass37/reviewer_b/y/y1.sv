module y1(input clk,input [31:0] d,input [4:0] k,output logic [31:0] o,p,r,output logic [63:0] w,output logic [15:0] z);
 logic [31:0] tb; logic [255:0] big; initial begin for(int i=0;i<32;i++) tb[i]=(i*i)%3==0; tb[7:4]={tb[4],tb[5],tb[6],tb[7]}; for(int i=0;i<32;i++) big[i*8+:8]=8'(i*7)^{8{tb[i]}}; big[15:8]=big[23:16]; end
 task automatic rev(input [31:0] x,output logic [31:0] y,inout logic [31:0] a); for(int i=0;i<32;i++) begin y[31-i]=x[i]; if(i>3) a[i]=y[31-i]^a[i-4]; end a[3:0]=y[3:0]; endtask
 function automatic logic [31:0] bs(input [31:0] x,input [4:0] n); logic [31:0] t; t=x; for(int s=0;s<5;s++) begin logic [31:0] u; for(int i=0;i<32;i++) u[i]=n[s]?t[(i+(1<<s))%32]:t[i]; t=u; end return t; endfunction
 logic [31:0] q,a; always_comb begin a=d; rev(d,q,a); o=q; p=a; r=bs(d,k)&tb; for(int i=0;i<4;i++) begin w[i*16+:8]=d[i*8+:8]; w[i*16+8+:8]=w[i*16+:8]+8'(i); if(k[0]) break; w[i*16+:4]='1; end end
 always_ff @(posedge clk) z<=big[k*8+:8]^w[k[1:0]*16+:16];
endmodule
