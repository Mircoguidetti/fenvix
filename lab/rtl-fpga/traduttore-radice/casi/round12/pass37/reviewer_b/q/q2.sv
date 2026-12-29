module q2(input clk,input [7:0] a,b,input [2:0] s,output logic [7:0] o1,o2,o3,output wire [3:0] g,output tri0 t,output logic [3:0] n);
 wire x1,x2; and #1 (x1,a[0],b[0],~s[0]); xnor (x2,x1,a[1]); nand (g[0],a[0],b[1]); buf (g[1],g[0]); not (g[2],x2); assign g[3]=x1; bufif1 (t,a[2],s[0]);
 function automatic void f(input logic [7:0] i,ref logic [7:0] o); o=i+1; if(i!=5) o=o*2; endfunction
 logic [7:0] tmp; always_comb begin f(a,tmp); o1=tmp; end
 always_comb begin case(s) inside [3'd0:3'd2]: o2=a; 3'd3,3'b1?0: o2=b; default: o2=a^b; endcase n=0; do n++; while(n<a[2:0]); unique if(s==1) o3=1; else if(s==2) o3=2; else o3=3; end
endmodule
