module w2(input ca,cb,rn,input [7:0] d,output logic [7:0] a,b,c,output logic t);
 logic [1:0] dv; always_ff @(posedge ca or negedge rn) if(!rn) dv<=0; else dv<=dv+1; wire c4=dv[1];
 always_ff @(posedge c4) a<=d; always_ff @(posedge cb) b<=a; always_ff @(posedge ca) if(dv==2) c<=a^b; always_ff @(posedge cb or posedge c4) if(c4) t<=0; else t<=~t^d[0];
endmodule
