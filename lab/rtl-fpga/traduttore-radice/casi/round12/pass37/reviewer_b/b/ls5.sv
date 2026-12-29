// ring NoC with interface array & struct flits, credits
typedef struct packed {logic [1:0] dst; logic [1:0] vc; logic [11:0] pl;} fl;
interface lk; logic v; fl f; logic [1:0] c; modport m(output v,f,input c); modport s(input v,f,output c); endinterface
module nd #(ID=0)(input clk,rst,lk.s i,lk.m o,input iv,input fl id,output logic ir,output logic ov,output fl od);
 fl b[2]; logic [1:0] n; logic [1:0] cr; wire here=i.v&&i.f.dst==ID; logic pop;
 assign ov=here, od=here?i.f:'0; assign pop = n!=0 && cr!=0; assign ir = n<2 && !(i.v&&!here);
 always_ff @(posedge clk) if(rst) begin n<=0; cr<=2; o.v<=0; i.c<=0; end else begin
   o.v<=pop; if(pop) begin o.f<=b[0]; b[0]<=b[1]; end i.c<= {1'b0,i.v}; cr<=cr-2'(pop)+o.c;
   if(i.v&&!here) b[n-pop]<=i.f; else if(iv&&ir) b[1'(n-pop)]<=id; n<=n-pop+((i.v&&!here)||(iv&&ir)); end
endmodule
module ls5 #(N=3)(input clk,rst,input [N-1:0] iv,input fl [N-1:0] id,output [N-1:0] ir,ov,output fl [N-1:0] od);
 lk l[N](); for(genvar g=0;g<N;g++) begin:n nd #(g) u(clk,rst,l[g],l[(g+1)%N],iv[g],id[g],ir[g],ov[g],od[g]); end
endmodule
