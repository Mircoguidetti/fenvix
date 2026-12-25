// top=cache clocks=clk=2
module cache #(parameter WAYS=2, SETS=8, LINE=128)(input clk, rst, input req, we, input [31:0] addr, input [31:0] wd, input [3:0] be, output logic hit, output logic [31:0] rd, output logic mreq, mwe, output logic [31:0] maddr, output logic [LINE-1:0] mwd, input mack, input [LINE-1:0] mrd, output logic stall);
 localparam OW=$clog2(LINE/8), IW=$clog2(SETS), TW=32-OW-IW;
 typedef struct packed {logic v, d; logic [TW-1:0] tag;} tag_t; tag_t tags[SETS][WAYS]; logic [LINE-1:0] data[SETS][WAYS]; logic [SETS-1:0] plru;
 wire [IW-1:0] ix = addr[OW+:IW]; wire [TW-1:0] tg = addr[31-:TW]; wire [$clog2(LINE/32)-1:0] wo = addr[OW-1:2];
 logic [WAYS-1:0] hv; logic hw; enum {S_IDLE, S_WB, S_FILL} st;
 always_comb begin for (int w=0;w<WAYS;w++) hv[w]=tags[ix][w].v && tags[ix][w].tag==tg; hw=hv[1]; hit=req && |hv && st==S_IDLE; rd=data[ix][hw][32*wo+:32]; stall=req&&!hit; end
 wire vic=plru[ix]; assign mreq = st!=S_IDLE; assign mwe=st==S_WB; assign maddr = st==S_WB ? {tags[ix][vic].tag,ix,{OW{1'b0}}} : {tg,ix,{OW{1'b0}}}; assign mwd=data[ix][vic];
 always_ff @(posedge clk) if (rst) begin st<=S_IDLE; plru<='0; foreach (tags[i,j]) tags[i][j]<='0; end else case (st)
  S_IDLE: if (hit) begin plru[ix]<=~hw; if (we) begin tags[ix][hw].d<=1; for (int b=0;b<4;b++) if (be[b]) data[ix][hw][{wo,2'(b),3'b0}+:8]<=wd[8*b+:8]; end end else if (req) st <= tags[ix][vic].v && tags[ix][vic].d ? S_WB : S_FILL;
  S_WB: if (mack) begin st<=S_FILL; tags[ix][vic].d<=0; end
  S_FILL: if (mack) begin st<=S_IDLE; data[ix][vic]<=mrd; tags[ix][vic]<='{v:1,d:0,tag:tg}; end endcase
endmodule
