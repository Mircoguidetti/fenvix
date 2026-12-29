// or-tree written in one vector: the most common shape
module t1(input clk,input [15:0] a,output logic o,output logic [3:0] ix,output logic [7:0] q,input [7:0] d);
 logic [30:0] n; logic [30:0][3:0] x; for(genvar i=0;i<16;i++) begin assign n[15+i]=a[i]; assign x[15+i]=4'(i); end for(genvar i=0;i<15;i++) begin assign n[i]=n[2*i+1]|n[2*i+2]; assign x[i]=n[2*i+1]?x[2*i+1]:x[2*i+2]; end assign o=n[0]; assign ix=x[0]; always_ff @(posedge clk) q<=o?d+ix:q;
endmodule
