// two clocks handshake + pulse sync + async-assert reset per domain + divided clock
// CLK=ca=4,cb=6@1 
module rsy(input c, input rn, output o); logic [2:0] s; always_ff @(posedge c or negedge rn) if (!rn) s<=0; else s<={s[1:0],1'b1}; assign o=s[2]; endmodule
module cdcs(input ca, input cb, input rn, input [15:0] d, input dv, output logic bz, output logic [15:0] q, output logic qv, output logic [7:0] dc);
 wire ra,rb; rsy a(ca,rn,ra), b(cb,rn,rb); logic rq,ak; logic [1:0] r2; logic r3; logic [1:0] a2; logic [15:0] h;
 always_ff @(posedge ca or negedge ra) if (!ra) begin rq<=0;a2<=0;h<=0; end else begin a2<={a2[0],ak}; if (dv&~bz) begin h<=d; rq<=~rq; end end assign bz = rq^a2[1];
 always_ff @(posedge cb or negedge rb) if (!rb) begin {r3,r2}<=0; ak<=0; qv<=0; q<=0; end else begin {r3,r2}<={r2,rq}; qv<=r3^r2[1]; if (r3^r2[1]) begin q<=h; ak<=r2[1]; end end
 logic dv2; always_ff @(posedge cb or negedge rb) if (!rb) dv2<=0; else dv2<=~dv2; always_ff @(posedge dv2) dc<=dc+q[7:0];
endmodule
