module two(input ca,cb,ra_n,rb_n,input push,pop,input [7:0] d,output [7:0] q,output full,empty);
  reg [7:0] m[8]; reg [3:0] wb,wg,rb,rg; reg [3:0] w1,w2,r1,r2;
  wire [3:0] wn=wb+(push&~full), rn=rb+(pop&~empty);
  always @(posedge ca or negedge ra_n) if(!ra_n) {wb,wg,r1,r2}<=0; else begin wb<=wn; wg<=wn^(wn>>1); r1<=rg; r2<=r1; end
  always @(posedge cb or negedge rb_n) if(!rb_n) {rb,rg,w1,w2}<=0; else begin rb<=rn; rg<=rn^(rn>>1); w1<=wg; w2<=w1; end
  always @(posedge ca) if(push&~full) m[wb[2:0]]<=d;
  assign q=m[rb[2:0]], full=wg=={~r2[3:2],r2[1:0]}, empty=rg==w2;
endmodule
