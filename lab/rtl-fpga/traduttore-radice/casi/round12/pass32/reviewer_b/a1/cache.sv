module cache #(parameter WAYS=2,SETS=8,TW=6)(input clk,rst, input req,we, input [TW+3+2-1:0] a, input [31:0] wd, input [3:0] be, output logic hit, output logic [31:0] rd, input fill, input [31:0] fd, output logic [TW:0] ev);
  typedef struct packed {logic v; logic d; logic [TW-1:0] t;} tag_t; tag_t tg [WAYS][SETS]; logic [31:0] da [WAYS][SETS]; logic [SETS-1:0] lru; logic [WAYS-1:0] h; wire [2:0] ix=a[4:2]; wire [TW-1:0] t=a[5+:TW];
  always_comb begin for(int w=0;w<WAYS;w++) h[w]=tg[w][ix].v && tg[w][ix].t==t; hit=req&|h; rd='0; for(int w=0;w<WAYS;w++) if(h[w]) rd|=da[w][ix]; ev={tg[lru[ix]][ix].d,tg[lru[ix]][ix].t}; end
  always_ff @(posedge clk) if(rst) begin lru<=0; for(int w=0;w<WAYS;w++) for(int s=0;s<SETS;s++) tg[w][s]<='0; end else begin if(hit) lru[ix]<=h[0]; for(int w=0;w<WAYS;w++) if(hit&&we&&h[w]) begin tg[w][ix].d<=1; for(int b=0;b<4;b++) if(be[b]) da[w][ix][b*8+:8]<=wd[b*8+:8]; end
    if(req&&!hit&&fill) begin tg[lru[ix]][ix]<='{v:1'b1,d:1'b0,t:t}; da[lru[ix]][ix]<=fd; lru[ix]<=~lru[ix]; end end
endmodule
