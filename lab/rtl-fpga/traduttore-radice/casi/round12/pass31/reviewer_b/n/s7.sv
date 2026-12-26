module s7(input [1:0] s, input [3:0] a, b, output logic [3:0] y, output logic z, output logic [1:0] o);
 logic [3:0] t; logic u; logic [1:0] m[2];
 always_comb begin case(1'b1) (s==0): t=a; (s==1): t=b; (s[1]): t=a^b; endcase y=t; t=t+1; z=^t; end
 always_comb begin if(s==0) u=a[0]; else if (s<2) u=a[1]; else if(s>=2) u=b[0]; m[u]=s; m[~u]=~s; o=m[a[0]]; end
endmodule
