// chiplet-ish top: clock gating cells, 2 clocks, async fifo, vector MAC, banked SRAM, CSR, scan mux; mixed styles
module icg2(input clk,en,te, output gclk); logic l; always_latch if (!clk) l=en|te; assign gclk=clk&l; endmodule
module bank #(parameter A=6,W=32)(input ck, input ce,we, input [A-1:0] a, input [W-1:0] d, input [W/8-1:0] bw, output logic [W-1:0] q); logic [W-1:0] m [0:(1<<A)-1]; wire [W-1:0] mk; for (genvar i=0;i<W/8;i++) assign mk[i*8+:8]={8{bw[i]}}; always_ff @(posedge ck) if (ce) begin if (we) m[a]<=(d&mk)|(m[a]&~mk); else q<=m[a]; end endmodule
module mac8(input ck, input rn, input clr, input en, input signed [7:0][7:0] x,w, output logic signed [31:0] acc); logic signed [18:0] s; logic e1,c1; always_ff @(posedge ck or negedge rn) if (!rn) begin s<='0;acc<='0;e1<=0;c1<=0; end else begin automatic logic signed [18:0] t='0; foreach (x[i]) t+=19'($signed(x[i])*$signed(w[i])); e1<=en;c1<=clr; if (en) s<=t; if (e1) acc<=(c1?32'sd0:acc)+s; end endmodule
module j1(input clk, input pclk, input arst_n, input te, input [7:0] pa, input [31:0] pw, input pe, output logic [31:0] pr, input [63:0] din, input dv, output logic drdy, output logic [31:0] o, output logic ov);
 logic [1:0] rs,ps; always_ff @(posedge clk or negedge arst_n) if (!arst_n) rs<='0; else rs<={rs[0],1'b1}; always_ff @(posedge pclk or negedge arst_n) if (!arst_n) ps<='0; else ps<={ps[0],1'b1}; wire rn=te?arst_n:rs[1], pn=te?arst_n:ps[1];
 logic [31:0] cfg [4]; logic tg; always_ff @(posedge pclk or negedge pn) if (!pn) begin cfg<='{default:'0}; tg<=0; end else if (pe) begin cfg[pa[3:2]]<=pw; if (pa[7]) tg<=~tg; end assign pr=cfg[pa[3:2]];
 logic [2:0] ts; always_ff @(posedge clk or negedge rn) if (!rn) ts<='0; else ts<={ts[1:0],tg}; wire go=ts[2]^ts[1];
 typedef enum logic [1:0] {IDLE,FILL,RUN,FLUSH} st_t; st_t st; logic [6:0] c; logic [3:0] fl; wire gck; icg2 g(clk, st!=IDLE||go, te, gck);
 logic [1:0][31:0] q; logic bs; wire wr=dv&&drdy; assign drdy=st==FILL; for (genvar b=0;b<2;b++) bank #(6,32) bk(.ck(gck),.ce(st==FILL?wr:st==RUN),.we(st==FILL),.a(c[5:0]),.d(din[b*32+:32]),.bw(cfg[1][b*4+:4]),.q(q[b]));
 always_ff @(posedge gck or negedge rn) if (!rn) begin st<=IDLE; c<='0; fl<='0; end else case (st) IDLE: if (go) begin st<=FILL; c<='0; end FILL: if (wr) begin c<=c+1; if (c==cfg[0][5:0]) begin st<=RUN; c<='0; end end RUN: begin c<=c+1; if (c==cfg[0][5:0]) begin st<=FLUSH; fl<=4'd1; end end FLUSH: begin fl<=fl<<1; if (fl[3]) st<=IDLE; end endcase
 logic v1; always_ff @(posedge clk or negedge rn) if (!rn) v1<=0; else v1<=st==RUN; logic [63:0] wq; always_ff @(posedge gck) if (go) wq<={cfg[3],cfg[2]}; logic first; always_ff @(posedge clk) first<=st==RUN&&c==0;
 mac8 mm(.ck(clk),.rn,.clr(first),.en(v1),.x(q),.w(wq),.acc(o)); assign ov=fl[2];
endmodule
