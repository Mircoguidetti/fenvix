module lzt #(parameter W=64)(input logic [W-1:0] x, output logic [$clog2(W):0] n, output logic [W-1:0] y);
 // conta zeri ad albero dentro un vettore solo
 localparam L=$clog2(W); logic [2*W-1:0] v; logic [2*W-1:0][L-1:0] ix; 
 for (genvar i=0;i<W;i++) begin assign v[W+i]=x[W-1-i]; assign ix[W+i]=L'(i); end
 for (genvar i=1;i<W;i++) begin assign v[i]=v[2*i]|v[2*i+1]; assign ix[i]=v[2*i]?ix[2*i]:ix[2*i+1]; end assign v[0]=0; assign ix[0]=0;
 assign n=v[1]?{1'b0,ix[1]}:(L+1)'(W); assign y=x<<n;
endmodule
