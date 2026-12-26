// t - clk=2
typedef struct packed {logic v; logic [2:0] tag; logic [7:0] dat;} ent_t;
module t(input clk, rst_n, input logic v, input logic [2:0] tag, input logic [7:0] d, input logic pop, input logic wk, input logic [2:0] wt, output logic [7:0] q, output logic ov, output logic full);
 ent_t [5:0] rs, rn; logic [5:0] rdy; int sel; always_comb begin rn=rs; ov=0; q='0; sel=-1; for(int i=0;i<6;i++) begin rdy[i]=rs[i].v&&!rs[i].tag[2]; if(wk&&rs[i].v&&rs[i].tag==wt) rn[i].tag[2]=0; end for(int i=5;i>=0;i--) if(rdy[i]) sel=i; if(sel>=0&&pop) begin ov=1; q=rs[sel].dat; rn[sel].v=0; end full=1; for(int i=0;i<6;i++) if(!rs[i].v) begin full=0; if(v) begin rn[i]='{v:1,tag:tag,dat:d}; end break; end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) rs<='0; else rs<=rn; endmodule
