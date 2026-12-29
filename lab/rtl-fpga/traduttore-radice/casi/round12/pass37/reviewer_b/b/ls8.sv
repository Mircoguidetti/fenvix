// CDC pulse sync + handshake + gray, three clocks, async reset synchronizer
module rs(input c,rn,output r); reg [1:0] s; always_ff @(posedge c or negedge rn) if(!rn) s<=0; else s<={s[0],1'b1}; assign r=s[1]; endmodule
module ls8(input ca,cb,rn,input p,input [7:0] d,output logic [7:0] q,output logic pq,output busy);
 wire ra,rb; rs a(ca,rn,ra); rs b(cb,rn,rb); logic t; logic [2:0] sb; logic [1:0] sa; logic [7:0] h;
 always_ff @(posedge ca or negedge ra) if(!ra) begin t<=0; sa<=0; h<=0; end else begin sa<={sa[0],sb[2]}; if(p&&!busy) begin t<=~t; h<=d; end end
 assign busy=t^sa[1];
 always_ff @(posedge cb or negedge rb) if(!rb) begin sb<=0; pq<=0; q<=0; end else begin sb<={sb[1:0],t}; pq<=sb[2]^sb[1]; if(sb[2]^sb[1]) q<=h; end
endmodule
