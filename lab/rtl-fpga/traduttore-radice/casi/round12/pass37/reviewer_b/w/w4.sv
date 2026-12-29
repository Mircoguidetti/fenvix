module w4(input ca,cb,rn,input [3:0] d,output logic [3:0] q,output logic p,v);
 // toggle pulse w/ ddr output & async set/reset with data
 logic [3:0] r,f; always_ff @(posedge ca) r<=d; always_ff @(negedge ca) f<=~d; assign q=ca?r:f; logic tg; always_ff @(posedge ca or negedge rn) if(!rn) tg<=0; else tg<=tg^d[0]; logic [2:0] s; always_ff @(posedge cb or negedge rn) if(!rn) s<=0; else s<={s[1:0],tg}; assign p=s[2]^s[1]; always_ff @(posedge p or negedge rn) if(!rn) v<=0; else v<=~v;
endmodule
