module w1(input ca,cb,rn,input s,input [7:0] d,input we,input [1:0] wa,ra,output logic [7:0] q,q2,output logic [3:0] n);
 // glitchless clock mux + mem written on muxed clock, read on other
 logic ea,eb; always_ff @(negedge ca or negedge rn) if(!rn) ea<=0; else ea<=~s&~eb; always_ff @(negedge cb or negedge rn) if(!rn) eb<=0; else eb<=s&~ea;
 wire g=(ca&ea)|(cb&eb); logic [7:0] m[4]; always_ff @(posedge g) if(we) m[wa]<=d; always_ff @(posedge ca) q<=m[ra]; always_ff @(posedge g or negedge rn) if(!rn) n<=0; else n<=n+1; always_ff @(posedge cb) q2<=m[ra]^{4'b0,n};
endmodule
