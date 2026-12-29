// AXI-lite like slave w/ skid + write strobes + unpacked struct typedef macros
`define AW(n,A,U) typedef struct packed {logic [A-1:0] addr; logic [2:0] prot; logic [U-1:0] user;} n``_aw_t;
`define W(n,D) typedef struct packed {logic [D-1:0] data; logic [D/8-1:0] strb;} n``_w_t;
`define REQ(n) typedef struct packed {n``_aw_t aw; logic aw_valid; n``_w_t w; logic w_valid; logic b_ready; n``_aw_t ar; logic ar_valid; logic r_ready;} n``_req_t; typedef struct packed {logic aw_ready,w_ready,b_valid; logic [1:0] b; logic ar_ready,r_valid; logic [31:0] r;} n``_rsp_t;
package axp; `AW(ax,8,2) `W(ax,32) `REQ(ax) endpackage
module o2 import axp::*;(input clk,rn,input ax_req_t q,output ax_rsp_t p,output logic [31:0] r0);
 logic [31:0] rg[4]; ax_aw_t aw; ax_w_t w; logic av,wv,bv,rv; logic [31:0] rd; assign p='{aw_ready:~av,w_ready:~wv,b_valid:bv,b:(aw.addr[7:4]!=0)?2'b10:2'b00,ar_ready:~rv,r_valid:rv,r:rd};
 wire go=av&wv&~bv; always_ff @(posedge clk or negedge rn) if(!rn) begin {av,wv,bv,rv}<='0; rg<='{default:32'hdead_beef}; rd<='0; aw<='0; w<='0; end else begin if(q.aw_valid&p.aw_ready) begin av<=1; aw<=q.aw; end if(q.w_valid&p.w_ready) begin wv<=1; w<=q.w; end if(go) begin av<=0; wv<=0; bv<=1; if(aw.addr[7:4]==0) for(int b=0;b<4;b++) if(w.strb[b]) rg[aw.addr[3:2]][8*b+:8]<=w.data[8*b+:8]; end if(bv&q.b_ready) bv<=0; if(q.ar_valid&p.ar_ready) begin rv<=1; rd<=rg[q.ar.addr[3:2]]; end else if(q.r_ready) rv<=0; end assign r0=rg[0];
endmodule
