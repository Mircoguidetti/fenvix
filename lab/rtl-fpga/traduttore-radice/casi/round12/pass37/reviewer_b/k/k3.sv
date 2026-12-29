// lane shuffle with descending unpacked, struct array slices, functions returning struct arrays
package kp; typedef struct packed {logic [3:0] a; logic signed [3:0] b;} t; typedef t [2:0] tv; function automatic tv rot(input tv x,input int n); for(int i=0;i<3;i++) rot[i]=x[(i+n)%3]; endfunction endpackage
module k3 import kp::*;(input clk,input tv x,input [1:0] n,output tv y,output logic signed [5:0] s,output logic [3:0] mx);
 tv r; always_comb begin r=rot(x,n); s='0; for(int i=2;i>=0;i--) s+=r[i].b; mx=r[0].a; for(int i=1;i<3;i++) mx=mx>r[i].a?mx:r[i].a; end always_ff @(posedge clk) begin y<=r; y[n].a<=mx; if(n==3) y[1:0]<={x[2],x[0]}; end
endmodule
