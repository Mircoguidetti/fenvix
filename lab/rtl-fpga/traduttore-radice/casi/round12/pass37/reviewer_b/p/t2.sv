// or-tree written in one vector: the most common shape
module t2(input clk,input [7:0] a,output logic o,output logic [2:0] ix,output logic [7:0] q,input [7:0] d);
 logic [14:0] n; logic [14:0][2:0] x; for(genvar i=0;i<8;i++) begin assign n[7+i]=a[i]; assign x[7+i]=3'(i); end for(genvar i=0;i<7;i++) begin assign n[i]=n[2*i+1]|n[2*i+2]; assign x[i]=n[2*i+1]?x[2*i+1]:x[2*i+2]; end assign o=n[0]; assign ix=x[0]; always_ff @(posedge clk) q<=o?d+ix:q;
endmodule
