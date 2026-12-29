// barrel/funnel shift 1024, byte aligner, reorder buffer w/ head/tail & search
module m2(input clk,rst,input [1023:0] x,input [9:0] s,input al,input [3:0] t,input [31:0] d,input cv,output logic [1023:0] y,output logic full,output logic [31:0] o,output logic ov);
 always_ff @(posedge clk) y<=al?{x,x}>>s:x<<s; logic [15:0] vl,dn; logic [31:0] m[16]; logic [3:0] h,tl; assign full=&vl;
 always_ff @(posedge clk) if(rst) begin vl<='0; dn<='0; h<=0; tl<=0; ov<=0; end else begin if(al&!full) begin vl[tl]<=1; dn[tl]<=0; tl<=tl+1; end if(cv&vl[t]) begin dn[t]<=1; m[t]<=d; end ov<=vl[h]&dn[h]; o<=m[h]; if(vl[h]&dn[h]) begin vl[h]<=0; h<=h+1; end end
endmodule
