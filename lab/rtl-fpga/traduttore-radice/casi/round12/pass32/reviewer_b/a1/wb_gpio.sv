`define FF(q,d,r) always_ff @(posedge clk or posedge rst) if(rst) q<=r; else q<=d;
module wb_gpio(input clk,rst, input cyc,stb,we, input [3:0] adr, input [15:0] dat_i, input [1:0] sel, output logic [15:0] dat_o, output logic ack, input [15:0] pin, output [15:0] pout, oe, output irq);
  logic [15:0] out_q,oe_q,ie_q,is_q,pol_q,s1,s2,s3; logic [15:0] out_d,oe_d,ie_d,is_d,pol_d; wire wr=cyc&stb&we&~ack; wire [15:0] bm={{8{sel[1]}},{8{sel[0]}}}; `define UPD(x) x``_d=(x``_q&~bm)|(dat_i&bm)
  always_comb begin out_d=out_q; oe_d=oe_q; ie_d=ie_q; pol_d=pol_q; is_d=is_q|((s2^s3)&(s2^~pol_q)); if(wr) case(adr) 4'h0: `UPD(out); 4'h1: `UPD(oe); 4'h2: `UPD(ie); 4'h3: is_d&=~(dat_i&bm); 4'h4: `UPD(pol); 4'h5: out_d|=dat_i&bm; 4'h6: out_d&=~(dat_i&bm); 4'h7: out_d^=dat_i&bm; endcase end
  `FF(out_q,out_d,'0) `FF(oe_q,oe_d,'0) `FF(ie_q,ie_d,16'h0) `FF(is_q,is_d,'0) `FF(pol_q,pol_d,'1) `FF({s3,s2,s1},{s2,s1,pin},'0) `FF(ack,cyc&stb&~ack,1'b0)
  always_ff @(posedge clk) if(cyc&stb&~we) dat_o <= adr[3]?s2:adr[2:0]==1?oe_q:adr[2:0]==2?ie_q:adr[2:0]==3?is_q:adr[2:0]==4?pol_q:out_q; assign pout=out_q, oe=oe_q, irq=|(is_q&ie_q);
endmodule
