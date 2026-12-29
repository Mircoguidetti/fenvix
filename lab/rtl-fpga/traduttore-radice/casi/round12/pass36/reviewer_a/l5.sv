// CDC handshake, 2 clocks, pulse sync, reset from other domain, memory across
module l5(input logic ca,cb,ra,rb,input logic s,input logic [15:0] d,output logic [15:0] q,output logic v,b);
 logic t,a1,a2,a3,b1,b2; logic [15:0] h; always_ff @(posedge ca or posedge ra) if (ra) begin t<=0; h<=0; b1<=0; b2<=0; end else begin b1<=a2; b2<=b1; if (s&&!b) begin t<=~t; h<=d; end end assign b=t^b2;
 always_ff @(posedge cb or posedge rb) if (rb) begin {a1,a2,a3}<=0; q<=0; v<=0; end else begin a1<=t; a2<=a1; a3<=a2; v<=a2^a3; if (a2^a3) q<=h; end endmodule
